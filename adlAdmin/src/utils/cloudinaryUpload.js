// utils/cloudinaryUpload.js

import cloudinary from "../config/cloudinary.js";
import path from "path";

export const uploadToCloudinary = (
  fileBuffer,
  folderName = "general",
  resourceType = "image",
  originalFilename = null
) => {
  return new Promise((resolve, reject) => {
    try {
      const options = {
        folder: folderName,
        resource_type: resourceType,
      };

      if (resourceType === "raw") {
        let filename = originalFilename
          ? path.basename(originalFilename)
          : `file_${Date.now()}.svga`;

        // Ensure .svga extension
        if (!filename.toLowerCase().endsWith(".svga")) {
          filename += ".svga";
        }

        // IMPORTANT:
        // For raw files, extension MUST be part of public_id
        options.public_id = filename;
      }

      const uploadStream = cloudinary.uploader.upload_stream(
        options,
        (error, result) => {
          if (error) {
            console.error("Cloudinary Upload Error:", error);
            return reject(error);
          }

          console.log("Cloudinary Result:", result);

          resolve(result);
        }
      );

      uploadStream.end(fileBuffer);
    } catch (error) {
      reject(error);
    }
  });
};