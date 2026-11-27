function toNullableNumber(value) {
  if (value === undefined || value === null || value === "") return null;
  const numero = Number(value);
  return Number.isFinite(numero) ? numero : null;
}

function toPositiveNumber(value) {
  const numero = toNullableNumber(value);
  return numero !== null && numero > 0 ? numero : null;
}

function toPositiveInteger(value) {
  const numero = toPositiveNumber(value);
  return numero !== null && Number.isInteger(numero) ? numero : null;
}

function normalizeText(value) {
  if (value === undefined || value === null) return null;
  const texto = String(value).trim();
  return texto === "" ? null : texto;
}

function parsePagination(query, porDefecto = 50, maximo = 200) {
  const parseEntero = (valor, alternativa) => {
    const numero = Number(valor);
    return Number.isInteger(numero) && numero >= 0 ? numero : alternativa;
  };
  const limite = Math.min(parseEntero(query.limit, porDefecto), maximo) || porDefecto;
  const offset = parseEntero(query.offset, 0);
  return { limite, offset };
}

function esDuplicado(error) {
  return Boolean(error && error.code === "ER_DUP_ENTRY");
}

module.exports = {
  toNullableNumber,
  toPositiveNumber,
  toPositiveInteger,
  normalizeText,
  parsePagination,
  esDuplicado,
};
