import LiveStreamModel from '../../models/livestream.model.js';

export const index = async (req, res) => {
  try {

    const { page = 1, limit = 10, search } = req.query;

    const result = await LiveStreamModel.getLiveStreams({
      page,
      limit,
      search
    });
  console.log(result,'get results');
    res.render('admin/pages/livestream/live_list', {
      streams: result.rows,
      query: req.query,
      pagination: {
        page: result.page,
        limit: result.limit,
        total: result.total
      }
    });

  } catch (err) {
    console.error(err);
    res.status(500).send("Error loading live streams");
  }
};
// controllers/admin/livePkController.js

export const getlivepk = async (req, res) => {
  try {
    const { page = 1, limit = 10, search } = req.query;

    const result = await LiveStreamModel.getLivePkList({
      page,
      limit,
      search
    });

    res.render("admin/pages/livestream/live_pk_list", {
      pkList: result.rows,
      query: req.query,
      pagination: {
        page: result.page,
        limit: result.limit,
        total: result.total
      }
    });

  } catch (err) {
    console.error(err);
    res.status(500).send("Error loading PK data");
  }
};