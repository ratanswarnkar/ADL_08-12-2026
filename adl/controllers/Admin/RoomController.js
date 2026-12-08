export const rooms = async (req, res) => {
   res.render("admin/rooms.ejs", {
    title: "Welcome to MVC Node.js",
    message: "This is EJS running with MVC pattern"
  });
};