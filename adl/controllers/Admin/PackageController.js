export const packages = async (req, res) => {
   res.render("admin/packages.ejs", {
    title: "Welcome to MVC Node.js",
    message: "This is EJS running with MVC pattern"
  });
};