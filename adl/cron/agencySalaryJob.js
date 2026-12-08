// jobs/agencySalaryJob.js

import db from "../config/db.js";

export const processAgencySalaryJob = async () => {

  const connection = await db.getConnection();

  try {

    await connection.beginTransaction();

    const now = new Date();

    const previousMonthDate = new Date(
      now.getFullYear(),
      now.getMonth() - 1,
      1
    );

    const salaryMonth = previousMonthDate.getMonth() + 1;
    const salaryYear = previousMonthDate.getFullYear();

    const [agencies] = await connection.execute(
      `
      SELECT
          a.id AS agency_id,
          a.owner_id
      FROM agencies a
      INNER JOIN users u
          ON u.id = a.owner_id
      WHERE a.is_deleted = 0
        AND a.status = 'active'
      `
    );

    for (const agency of agencies) {

      const [earningRows] = await connection.execute(
        `
        SELECT COALESCE(SUM(agency_income), 0) AS salary_superbeans
        FROM agency_earnings
        WHERE agency_id = ?
          AND YEAR(earning_date) = ?
          AND MONTH(earning_date) = ?
        `,
        [
          agency.agency_id,
          salaryYear,
          salaryMonth
        ]
      );

      const salary = Number(
        earningRows[0]?.salary_superbeans || 0
      );

      if (salary <= 0) {
        continue;
      }

      // Idempotency check
      const [alreadyProcessed] = await connection.execute(
        `
        SELECT id
        FROM agency_salary_history
        WHERE agency_id = ?
          AND user_id = ?
          AND salary_month = ?
          AND salary_year = ?
        LIMIT 1
        `,
        [
          agency.agency_id,
          agency.owner_id,
          salaryMonth,
          salaryYear
        ]
      );

      if (alreadyProcessed.length) {
        continue;
      }

      // Credit SuperBeans
      await connection.execute(
        `
        UPDATE users
        SET superbeans = COALESCE(superbeans, 0) + ?
        WHERE id = ?
        `,
        [
          salary,
          agency.owner_id
        ]
      );
      await connection.execute(
          `
          INSERT INTO superbeans_history
          (
            user_id,
            amount,
            transaction_type,
            description,
            created_at
          )
          VALUES (?, ?, 'agency_salary',  ?, NOW())
          `,
          [
            agency.owner_id,
            salary,
            `Agency salary credited for ${salaryYear}-${String(salaryMonth).padStart(2, "0")}`
          ]
        );
      // History
      await connection.execute(
        `
        INSERT INTO agency_salary_history
        (
          agency_id,
          user_id,
          salary_month,
          salary_year,
          salary_superbeans,
          status,
          credited_at
        )
        VALUES (?, ?, ?, ?, ?, 'credited', NOW())
        `,
        [
          agency.agency_id,
          agency.owner_id,
          salaryMonth,
          salaryYear,
          salary
        ]
      );
    }

    await connection.commit();

    console.log(
      `Agency salary processed for ${salaryYear}-${salaryMonth}`
    );

  } catch (error) {

    await connection.rollback();

    console.error(
      "Agency Salary Job Error:",
      error
    );

  } finally {
    connection.release();
  }
};