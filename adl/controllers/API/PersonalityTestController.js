import { TestModel } from "../../models/testModel.js";
import { QuestionModel } from "../../models/questionsModel.js";
import { OptionModel } from "../../models/OptionModel.js";
import { ResponseModel } from "../../models/ResponseModel.js";
import { PersonalityService } from "../../helpers/PersonalityService.js";

export const PersonalityTestController = {
     async getallTest(req, res) {
    try {
       const getallTest = await TestModel.getAllTests();
       res.json({ 
           status: true,
           message: "Get Tests successfully",
           TestsList:getallTest 
       });
    } catch (err) {
      res.status(500).json({ message: err.message });
    }
  },
   async getResultsWithTest(req, res) {
  try {
    const { userId } = req.params;

    const rows = await ResponseModel.getResultsWithTest(userId);

    if (!rows.length) {
      return res.json({
        status: true,
        message: "No test results found",
        finalAnalytics: {
          finalPercent: 0,
          totalTests: 0,
          bestPercent: 0,
          lowestPercent: 0,
          averagePercent: 0,
          rating: "No Data",
          lastTest: null,
          trend: "No Data"
        },
        resultList: []
      });
    }

    let totalPercent = 0;
    let bestPercent = 0;
    let lowestPercent = 100;

    rows.forEach((row) => {
      const result = JSON.parse(row.result_data);
      const percent = Number(result.percent || 0);

      totalPercent += percent;
      if (percent > bestPercent) bestPercent = percent;
      if (percent < lowestPercent) lowestPercent = percent;
    });

    const totalTests = rows.length;
    const averagePercent = Math.round(totalPercent / totalTests);
    const finalPercent = averagePercent;

    // RATING LOGIC
    let rating = "Average";

    if (finalPercent >= 85) rating = "Excellent";
    else if (finalPercent >= 70) rating = "Good";
    else if (finalPercent >= 50) rating = "Average";
    else rating = "Poor";

    // LAST TEST DETAILS
    const lastTest = rows[0]; // because results are ordered DESC

    // TREND: Compare last 2 tests
    let trend = "Not Enough Data";
    if (rows.length >= 2) {
      const last = JSON.parse(rows[0].result_data).percent;
      const previous = JSON.parse(rows[1].result_data).percent;

      if (last > previous) trend = "Improving";
      else if (last < previous) trend = "Declining";
      else trend = "Stable";
    }

    const finalAnalytics = {
      finalPercent,
      totalTests,
      bestPercent,
      lowestPercent,
      averagePercent,
      rating,
      lastTest: {
        testId: lastTest.test_id,
        testTitle: lastTest.title,
        percent: JSON.parse(lastTest.result_data).percent,
        date: lastTest.created_at
      },
      trend
    };

    return res.json({
      status: true,
      message: "Get Results successfully",
      finalAnalytics,
      resultList: rows
    });

  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}
,
async getTest(req, res) {
  try {
    const { testId } = req.params;
     const testRow = await TestModel.getTest(testId);
    if (!testRow) return res.status(404).json({ message: "Test not found" });
    const test = JSON.parse(JSON.stringify(testRow));

    // Get questions
    const questionRows = await QuestionModel.getQuestions(testId);
    const questions = JSON.parse(JSON.stringify(questionRows));

    if (!questions.length) {
      return res.json({ test, questions: [] });
    }

    // Get options
    const questionIds = questions.map(q => q.id);
    const optionRows = await OptionModel.getOptions(questionIds);
    const options = JSON.parse(JSON.stringify(optionRows));

    // Nest options
    const nestedQuestions = questions.map(q => ({
      ...q,
      options: options.filter(o => o.question_id === q.id)
    }));

    res.json({ test, questions: nestedQuestions });

  } catch (err) {
    console.error(err);
    res.status(500).json({ message: err.message });
  }
},

   async submitTest(req, res) {
    try {
       
      const { user_id, answers,testId } = req.body;
       const optionIds = answers.map(a => a.option_id);
      const [options] = await OptionModel.getOptionsByIds(optionIds);
      const scores = PersonalityService.computeScores(answers, options);
      await ResponseModel.saveResponses(user_id, testId, answers);
      await ResponseModel.saveResult(user_id, testId, scores);
      res.json({ success: true,message:"Test submit successfully", result: {  scores } });
    } catch (err) {
      res.status(500).json({ message: err.message });
    }
  }

};
