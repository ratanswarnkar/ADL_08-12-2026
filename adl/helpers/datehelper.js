export const calculateAge = (dob) => {
  try {
    if (!dob) return null;

    const birthDate = new Date(dob);
    const today = new Date();

    let age = today.getFullYear() - birthDate.getFullYear();
    const monthDiff = today.getMonth() - birthDate.getMonth();

    // Adjust age if birthday is not reached yet in current year
    if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < birthDate.getDate())) {
      age--;
    }

    return age;
  } catch (err) {
    return null;
  }
};

export const getRashiByName = (name) => {
  try {
    if (!name || typeof name !== "string") return null;

    const first = name.trim().toUpperCase()[0];

    const rashiMap = {
      A: "Aries", L: "Aries", E: "Aries", I: "Aries",
      U: "Taurus", V: "Taurus",
      K: "Gemini", G: "Gemini",
      H: "Cancer",
      M: "Leo",
      P: "Virgo",
      R: "Libra",
      N: "Scorpio",
      Y: "Sagittarius", B: "Sagittarius",
      C: "Capricorn", S: "Capricorn",
      D: "Pisces", T: "Pisces",
    };

    return rashiMap[first] || null;
  } catch (err) {
    return null;
  }
};

