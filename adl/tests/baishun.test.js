import assert from 'assert';
import crypto from 'crypto';
import pool from '../config/db.js';
import {
  BAISHUN_ERROR,
  generateBaishunSignature,
} from '../services/gameProvider/baishunConfigService.js';
import {
  changeBalance,
  consumeAuthCodeAndIssueSSToken,
  getUserInfoBySSToken,
  issueAuthCode,
  refreshSSToken,
} from '../services/gameProvider/baishunService.js';

async function runTests() {
  console.log('🧪 Running BAISHUN integration tests...');

  // 1. Signature test (MD5 lowercase 32 hex chars)
  const sig = generateBaishunSignature('5f0eb04d7603a9d8', 'TEST_PLACEHOLDER_VALUE_1', 1682674598);
  assert.strictEqual(sig.length, 32, 'Signature must be 32 hex chars');
  assert.strictEqual(sig, sig.toLowerCase(), 'Signature must be lowercase');
  const expected = crypto
    .createHash('md5')
    .update('5f0eb04d7603a9d8TEST_PLACEHOLDER_VALUE_11682674598', 'utf8')
    .digest('hex');
  assert.strictEqual(sig, expected);

  // Create an isolated test user + wallet
  const testUsername = `bs_test_${Date.now()}`;
  const [userRes] = await pool.query(
    `INSERT INTO users (username, name, status) VALUES (?, 'BS Test Player', 1)`,
    [testUsername]
  );
  const testUserId = userRes.insertId;
  await pool.query(
    `INSERT INTO user_wallets (user_id, golds, diamonds) VALUES (?, 0, 1000)`,
    [testUserId]
  );

  try {
    // 2. One-time code issuance and consumption
    const code = await issueAuthCode(testUserId, 1016, 'room_test_1');
    assert.ok(code && code.length > 10, 'Auth code should be generated');

    const firstConsume = await consumeAuthCodeAndIssueSSToken({ userId: testUserId, code });
    assert.strictEqual(firstConsume.error, BAISHUN_ERROR.SUCCESS);
    assert.ok(firstConsume.data.ss_token);
    assert.strictEqual(firstConsume.user_info.balance, 1000);

    // Reusing the same code must fail with 1001
    const secondConsume = await consumeAuthCodeAndIssueSSToken({ userId: testUserId, code });
    assert.strictEqual(secondConsume.error, BAISHUN_ERROR.DATA_ERROR);

    const ssToken = firstConsume.data.ss_token;

    // 3. Query user info
    const userInfoRes = await getUserInfoBySSToken({
      userId: testUserId,
      ssToken,
      gameId: 1016,
    });
    assert.strictEqual(userInfoRes.error, BAISHUN_ERROR.SUCCESS);
    assert.strictEqual(userInfoRes.data.balance, 1000);

    // 4. Refresh ss_token
    const refreshRes = await refreshSSToken({
      userId: testUserId,
      ssToken,
      gameId: 1016,
    });
    assert.strictEqual(refreshRes.error, BAISHUN_ERROR.SUCCESS);
    assert.notStrictEqual(refreshRes.data.ss_token, ssToken);

    const activeToken = refreshRes.data.ss_token;

    // 5. Bet debit (-200)
    const betOrderId = `order_bet_${Date.now()}`;
    const betRes = await changeBalance({
      user_id: String(testUserId),
      ss_token: activeToken,
      currency_diff: -200,
      diff_msg: 'bet',
      game_id: 1016,
      room_id: 'room_test_1',
      game_round_id: 'round_1',
      order_id: betOrderId,
      change_time_at: Math.floor(Date.now() / 1000),
    });
    assert.strictEqual(betRes.error, BAISHUN_ERROR.SUCCESS);
    assert.strictEqual(betRes.data.currency_balance, 800);

    // 6. Insufficient balance (-900 when balance is 800) -> 1008
    const failBetRes = await changeBalance({
      user_id: String(testUserId),
      ss_token: activeToken,
      currency_diff: -900,
      diff_msg: 'bet',
      game_id: 1016,
      room_id: 'room_test_1',
      game_round_id: 'round_1',
      order_id: `order_fail_${Date.now()}`,
    });
    assert.strictEqual(failBetRes.error, BAISHUN_ERROR.INSUFFICIENT_BALANCE);

    // 7. Settlement credit (+500) + Idempotent retry on same order_id
    const winOrderId = `order_win_${Date.now()}`;
    const winRes1 = await changeBalance({
      user_id: String(testUserId),
      ss_token: activeToken,
      currency_diff: 500,
      diff_msg: 'result',
      game_id: 1016,
      room_id: 'room_test_1',
      game_round_id: 'round_1',
      order_id: winOrderId,
    });
    assert.strictEqual(winRes1.error, BAISHUN_ERROR.SUCCESS);
    assert.strictEqual(winRes1.data.currency_balance, 1300);

    // Retry with identical order_id must NOT double-credit
    const winRes2 = await changeBalance({
      user_id: String(testUserId),
      ss_token: activeToken,
      currency_diff: 500,
      diff_msg: 'result',
      game_id: 1016,
      room_id: 'room_test_1',
      game_round_id: 'round_1',
      order_id: winOrderId,
    });
    assert.strictEqual(winRes2.error, BAISHUN_ERROR.SUCCESS);
    assert.strictEqual(winRes2.data.currency_balance, 1300);

    // 8. Bot message should not alter balance
    const botRes = await changeBalance({
      user_id: String(testUserId),
      ss_token: activeToken,
      currency_diff: -500,
      diff_msg: 'bet',
      msg_type: 'robot_bet',
      game_id: 1016,
      order_id: `order_bot_${Date.now()}`,
    });
    assert.strictEqual(botRes.error, BAISHUN_ERROR.SUCCESS);

    const [walletCheck] = await pool.query(
      'SELECT golds, diamonds FROM user_wallets WHERE user_id = ?',
      [testUserId]
    );
    assert.strictEqual(
      Number(walletCheck[0].golds) + Number(walletCheck[0].diamonds),
      1300
    );

    const [txCheck] = await pool.query(
      "SELECT COUNT(*) AS cnt FROM diamond_transactions WHERE user_id = ? AND reference_type = 'baishun_game'",
      [testUserId]
    );
    assert.strictEqual(Number(txCheck[0].cnt), 2);

    // 9. Unified wallet fallback: user with balance only in golds (e.g. legacy/migrated coins)
    await pool.query('UPDATE user_wallets SET golds = 500, diamonds = 0 WHERE user_id = ?', [
      testUserId,
    ]);
    const legacyInfo = await getUserInfoBySSToken({
      userId: testUserId,
      ssToken: activeToken,
      gameId: 1016,
    });
    assert.strictEqual(legacyInfo.data.balance, 500);
    const legacyBet = await changeBalance({
      user_id: String(testUserId),
      ss_token: activeToken,
      currency_diff: -100,
      diff_msg: 'bet',
      game_id: 1016,
      order_id: `order_legacy_${Date.now()}`,
    });
    assert.strictEqual(legacyBet.error, BAISHUN_ERROR.SUCCESS);
    assert.strictEqual(legacyBet.data.currency_balance, 400);

    console.log('✅ All 9 BAISHUN backend integration assertions passed!');
  } finally {
    // Cleanup test records
    await pool.query('DELETE FROM gold_transactions WHERE user_id = ?', [testUserId]);
    await pool.query('DELETE FROM diamond_transactions WHERE user_id = ?', [testUserId]);
    await pool.query('DELETE FROM baishun_balance_orders WHERE user_id = ?', [testUserId]);
    await pool.query('DELETE FROM baishun_ss_tokens WHERE user_id = ?', [testUserId]);
    await pool.query('DELETE FROM baishun_auth_codes WHERE user_id = ?', [testUserId]);
    await pool.query('DELETE FROM user_wallets WHERE user_id = ?', [testUserId]);
    await pool.query('DELETE FROM users WHERE id = ?', [testUserId]);
    await pool.end();
  }
}

runTests()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error('❌ Test failed:', err);
    process.exit(1);
  });
