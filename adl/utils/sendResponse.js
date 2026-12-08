// const sendResponse = (res, statusCode, success, message, data = null) => {
//   const response = { success, message };
//   if (data !== null) response.data = data;
//   return res.status(statusCode).json(response);
// };

// export default sendResponse;
const sendResponse = (res, statusCode, success, message, data = null) => {
  let response = {};

  // 👉 Agar success boolean nahi hai → shift args
  if (typeof success !== "boolean") {
    data = message || null;
    message = success;
    success = undefined;
  }

  // 👉 Only add success if provided
  if (typeof success === "boolean") {
    response.success = success;
  }

  response.message = message;

  // 👉 Always return data (empty object if null)
  response.data = data !== null ? data : {};

  return res.status(statusCode).json(response);
};

export default sendResponse;