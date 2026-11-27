function aFechaLocal(value) {
  if (value instanceof Date) return value;
  if (typeof value !== "string" || !value) return new Date(value);

  const soloFecha = /^(\d{4})-(\d{2})-(\d{2})/.exec(value);
  if (soloFecha) {
    return new Date(
      Number(soloFecha[1]),
      Number(soloFecha[2]) - 1,
      Number(soloFecha[3])
    );
  }

  return new Date(value.replace(" ", "T"));
}

export function formatDateLocal(value, conAnio = true) {
  const fecha = aFechaLocal(value);
  if (Number.isNaN(fecha.getTime())) return "—";

  const dia = String(fecha.getDate()).padStart(2, "0");
  const mes = String(fecha.getMonth() + 1).padStart(2, "0");

  return conAnio ? `${dia}/${mes}/${fecha.getFullYear()}` : `${dia}/${mes}`;
}
