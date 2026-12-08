import db from '../config/db.js';

const LiveStreamModel = {

  async getLiveStreams({ page = 1, limit = 10, search } = {}) {
  const offset = (page - 1) * limit;

  let where = "WHERE 1=1";
  let params = [];

  if (search) {
    where += ` AND (u.name LIKE ? OR ls.channel_name LIKE ?)`;
    params.push(`%${search}%`, `%${search}%`);
  }

  // 🔢 COUNT
  const [[countResult]] = await db.query(
    `SELECT COUNT(*) as total FROM live_streams ls 
     LEFT JOIN users u ON u.id = ls.host_id 
     ${where}`,
    params
  );

  const total = countResult.total;

  // 📊 DATA QUERY
  const dataSql = `
    SELECT 
      ls.id,
      ls.channel_name,
      ls.is_live,
      ls.started_at,
      ls.ended_at,
      ls.total_viewers,
      ls.created_at,
      u.name AS host_name,

      IFNULL(lp.total_participants, 0) AS total_participants,

      IFNULL(gt.total_host_earning, 0) AS total_earning,
      IFNULL(gt.total_platform_earning, 0) AS platform_earning,

      TIMESTAMPDIFF(
        SECOND,
        ls.started_at,
        IFNULL(ls.ended_at, NOW())
      ) AS total_live_seconds

    FROM live_streams ls

    LEFT JOIN users u ON u.id = ls.host_id

    LEFT JOIN (
      SELECT live_id, COUNT(*) AS total_participants
      FROM live_participants
      GROUP BY live_id
    ) lp ON lp.live_id = ls.id

    LEFT JOIN (
      SELECT 
        live_id,
        SUM(host_earning) AS total_host_earning,
        SUM(platform_earning) AS total_platform_earning
      FROM live_stream_gift_transactions
      GROUP BY live_id
    ) gt ON gt.live_id = ls.id

    ${where}

    ORDER BY ls.id DESC
    LIMIT ? OFFSET ?
  `;

  const [rows] = await db.query(dataSql, [
    ...params,
    Number(limit),
    Number(offset)
  ]);

  return {
    rows,
    total,
    page: Number(page),
    limit: Number(limit)
  };
},
  // models/LivePkModel.js// models/LivePkModel.js

  async getLivePkList({ page = 1, limit = 10, search } = {}) {
      const offset = (page - 1) * limit;
      let where = "WHERE 1=1";
      let params = [];
      if (search) {
        where += ` AND (ua.name LIKE ? OR ub.name LIKE ?)`;
        params.push(`%${search}%`, `%${search}%`);
      }
      // 🔢 COUNT
      const [[countResult]] = await db.query(
        `
        SELECT COUNT(*) as total
        FROM live_pk_sessions pk
    
        LEFT JOIN live_pk_participants pa 
          ON pa.pk_id = pk.id AND pa.team = 'A'
        LEFT JOIN users ua 
          ON ua.id = pa.user_id
    
        LEFT JOIN live_pk_participants pb 
          ON pb.pk_id = pk.id AND pb.team = 'B'
        LEFT JOIN users ub 
          ON ub.id = pb.user_id
    
        ${where}
        `,
        params
      );
    
      const total = countResult.total;
      const [rows] = await db.query(
        `
        SELECT 
          pk.id,
          pk.mode,
          pk.status,
          pk.start_time,
          pk.end_time,
          pk.winner,
          ua.name AS user_a_name,
          ub.name AS user_b_name,
          IFNULL(pa.gift_value, 0) AS team_a_gift,
          IFNULL(pb.gift_value, 0) AS team_b_gift,
          TIMESTAMPDIFF(
            SECOND,
            pk.start_time,
            IFNULL(pk.end_time, NOW())
          ) AS total_seconds
        FROM live_pk_sessions pk
        LEFT JOIN live_pk_participants pa 
          ON pa.pk_id = pk.id AND pa.team = 'red'
        LEFT JOIN users ua 
          ON ua.id = pa.user_id
        LEFT JOIN live_pk_participants pb 
          ON pb.pk_id = pk.id AND pb.team = 'blue'
        LEFT JOIN users ub 
          ON ub.id = pb.user_id
        ${where}
        ORDER BY pk.id DESC
        LIMIT ? OFFSET ?
        `,
        [...params, Number(limit), Number(offset)]
      );
    
      return {
        rows,
        total,
        page: Number(page),
        limit: Number(limit)
      };
    }

};

export default LiveStreamModel;