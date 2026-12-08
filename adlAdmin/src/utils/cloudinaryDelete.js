import cloudinary from "../config/cloudinary.js";

export const deleteFromCloudinary = async (publicId) => {
  if (!publicId) {
    throw new Error("Cloudinary public_id is missing");
  }

  const result = await cloudinary.uploader.destroy(publicId, {
    resource_type: "image"
  });

  // Cloudinary returns:
  // { result: "ok" }        → deleted
  // { result: "not found" } → already deleted
  if (result.result !== "ok" && result.result !== "not found") {
    throw new Error(`Cloudinary deletion failed: ${result.result}`);
  }

  return result;
};
