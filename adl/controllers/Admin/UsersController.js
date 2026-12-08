export const users = async (req, res) => {
   res.render("admin/users.ejs", {
    title: "Welcome to MVC Node.js",
    message: "This is EJS running with MVC pattern"
  });
};