const test = require("node:test");
const assert = require("node:assert/strict");

const { contactSchema } = require("./contact");

const validContact = {
  name: "Ferid Saad",
  email: "ferid@example.com",
  subject: "Test API",
  message: "Ceci est un message de test valide.",
};

test("accepte un contact valide", () => {
  const result = contactSchema.safeParse(validContact);
  assert.equal(result.success, true);
});

test("refuse un nom trop court", () => {
  const result = contactSchema.safeParse({
    ...validContact,
    name: "A",
  });
  assert.equal(result.success, false);
});

test("refuse une adresse email invalide", () => {
  const result = contactSchema.safeParse({
    ...validContact,
    email: "email-invalide",
  });
  assert.equal(result.success, false);
});

test("refuse un message trop court", () => {
  const result = contactSchema.safeParse({
    ...validContact,
    message: "Court",
  });
  assert.equal(result.success, false);
});

test("refuse les champs supplémentaires", () => {
  const result = contactSchema.safeParse({
    ...validContact,
    role: "admin",
  });
  assert.equal(result.success, false);
});

test("nettoie les espaces autour des champs", () => {
  const result = contactSchema.safeParse({
    ...validContact,
    name: "  Ferid Saad  ",
    email: "  ferid@example.com  ",
  });

  assert.equal(result.success, true);
  assert.equal(result.data.name, "Ferid Saad");
  assert.equal(result.data.email, "ferid@example.com");
});

test("accepte un sujet facultatif", () => {
  const { subject, ...contactWithoutSubject } = validContact;
  const result = contactSchema.safeParse(contactWithoutSubject);

  assert.equal(result.success, true);
});
