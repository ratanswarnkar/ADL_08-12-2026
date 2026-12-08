export const parseNotificationTemplate = (template, variables = {}) => {
  let titles= template.title;
  let descriptions = template.description;

  Object.keys(variables).forEach((key) => {
    const value = variables[key];

    titles = titles.replaceAll(`{${key}}`, value);
    descriptions = descriptions.replaceAll(`{${key}}`, value);
  });

  return {
    titles,
    descriptions
  };
};
