export const boolToInt = (value) => {
  if (value === true) return 1;
  if (value === false) return 0;
  return value;
};

export const intToBool = (value) => {
  if (value === 1 || value === "1") return true;
  if (value === 0 || value === "0") return false;
  return value; // non-boolean fields remain same
};