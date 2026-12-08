import FamilyTrend from "../../models/familyTrendModel.js";

/* CREATE POST */

export const createFamilyPost = async (req, res) => {

  try {

    const { family_id, user_id, post_type, content, media_urls } = req.body;
    const post_id = await FamilyTrend.createPost({
      family_id,
      user_id,
      post_type,
      content
    });

    /* INSERT MEDIA */

    if (media_urls && media_urls.length > 0) {

      await FamilyTrend.addPostMedia(post_id, media_urls);

    }

    res.json({
      success: true,
      message: "Post created",
      post_id: post_id
    });

  } catch (error) {

    console.log(error);

    res.status(500).json({
      success: false,
      message: "Server error"
    });

  }

};

/* GET FAMILY POSTS */
export const getFamilyPosts = async (req, res) => {

  try {
    const family_id = req.params.family_id;
    const posts = await FamilyTrend.getFamilyPosts(family_id);
    res.json({
      success: true,
      data: posts
    });
  } catch (error) {
    console.log(error);
    res.status(500).json({
      success: false
    });

  }

};
/* DELETE POST */
export const deleteFamilyPost = async (req, res) => {

  try {

    const id = req.params.id;

    await FamilyTrend.deletePost(id);

    res.json({
      success: true,
      message: "Post deleted"
    });

  } catch (error) {

    console.log(error);

    res.json({
      success: false
    });

  }

};
export const toggleLikePost = async (req,res)=>{
 try{

  const {post_id,user_id} = req.body;

  const result = await FamilyTrend.toggleLike(post_id,user_id);

  res.json({
   success:true,
   action:result.status
  });

 }catch(err){

  console.log(err);

  res.json({
   success:false
  });

 }
};
export const addComment = async(req,res)=>{
     try{
      const {post_id,user_id,comment} = req.body;
      const id = await FamilyTrend.addComment(post_id,user_id,comment);
      res.json({
       success:true,
       comment_id:id
      });
     }catch(err){
      console.log(err);
      res.json({success:false});
     }
};

/* GET COMMENTS */
export const getComments = async(req,res)=>{
     try{
      const post_id = req.params.post_id;
      const comments = await FamilyTrend.getComments(post_id);
      res.json({
       success:true,
       data:comments
      });
     }catch(err){
      res.json({success:false});
     }
};
export const getPostDetails = async (req, res) => {

  try {

    const post_id = req.params.post_id;

    const data = await FamilyTrend.getPostDetails(post_id);

    if (!data) {
      return res.json({
        success: false,
        message: "Post not found"
      });
    }

    res.json({
      success: true,
      data: data
    });

  } catch (err) {

    console.log(err);

    res.json({
      success: false
    });

  }

};