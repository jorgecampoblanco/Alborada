const $ = (selector) => document.querySelector(selector);
const start = new Date(
  new Intl.DateTimeFormat("sv-SE", { timeZone: "America/Lima" }).format(
    new Date(),
  ) + "T12:00:00Z",
);
const schedule = [
  ["Dra. Vera Campos", "Dr. Jaime Pardo"],
  ["Dr. Martín Prado", "Dra. Sofía Torres"],
  ["Dra. Inés Ríos", "Dr. Luis Casas"],
];
const dateAt = (n) => new Date(start.getTime() + 86400000 * n);
const format = (n, opts = { day: "numeric", month: "short" }) =>
  dateAt(n).toLocaleDateString("es-PE", { ...opts, timeZone: "UTC" });
let day = 1,
  week = 0,
  time = "",
  booking = null;
if (!dateAt(day).getUTCDay()) day++;
function render() {
  const spec = $("#specialty").selectedIndex,
    specialty = $("#specialty").value;
  const weekday = dateAt(day).getUTCDay(),
    doctor = schedule[spec][weekday % 2];
  $("#prev").disabled = week === 0;
  $("#next").disabled = week === 3;
  const first = 1 + week * 7;
  const last = first + 6;
  const month = new Intl.DateTimeFormat("es-PE", {
    month: "long",
    year: "numeric",
    timeZone: "UTC",
  });
  const span = new Intl.DateTimeFormat("es-PE", {
    day: "numeric",
    month: "short",
    timeZone: "UTC",
  });
  $("#range").textContent = month.formatRange(dateAt(first), dateAt(last));
  $("#interval").textContent =
    span.formatRange(dateAt(first), dateAt(last)) +
    " · Semana " +
    (week + 1) +
    " de 4";
  $("#days").replaceChildren();
  for (let n = first; n < first + 7; n++) {
    const b = document.createElement("button");
    b.innerHTML =
      format(n, { weekday: "short" }) + "<b>" + dateAt(n).getUTCDate() + "</b>";
    b.setAttribute("aria-pressed", day === n);
    b.tabIndex = day === n ? 0 : -1;
    const closed =
      !dateAt(n).getUTCDay() || (spec === 2 && dateAt(n).getUTCDay() === 6);
    b.classList.toggle("closed", closed);
    b.setAttribute(
      "aria-label",
      format(n, { weekday: "long", day: "numeric", month: "long" }) +
        (closed ? ", sin atención" : ""),
    );
    b.onclick = () => {
      day = n;
      time = "";
      render();
      $("#days [aria-pressed=true]").focus();
    };
    $("#days").append(b);
  }
  const open = weekday !== 0 && !(spec === 2 && weekday === 6);
  $("#doctor").innerHTML = open
    ? "<strong>" +
      doctor +
      "</strong><p>" +
      specialty +
      " · " +
      format(day) +
      "</p>"
    : weekday
      ? "Sin atención de odontología los sábados."
      : "Centro cerrado el domingo.";
  $("#times").replaceChildren();
  if (open) {
    const hours =
      spec === 1
        ? ["10:00", "10:30", "11:00", "11:30", "12:00", "12:30"]
        : [
            "08:00",
            "08:30",
            "09:00",
            "09:30",
            "10:00",
            "10:30",
            "11:00",
            "11:30",
            "12:00",
            "12:30",
            "13:00",
            "13:30",
          ];
    for (const h of hours) {
      const b = document.createElement("button");
      b.textContent = h;
      b.disabled =
        h === "09:00" ||
        h === "11:00" ||
        (booking?.day === day &&
          booking.specialty === specialty &&
          booking.time === h);
      b.setAttribute("aria-pressed", time === h);
      if (b.disabled) b.setAttribute("aria-label", h + " ocupado");
      b.onclick = () => {
        time = h;
        render();
        $("#times [aria-pressed=true]").focus();
      };
      $("#times").append(b);
    }
  }
  const describe = (slot) =>
    `<b>${slot.specialty}</b><p>${slot.doctor}<br>${format(slot.day, { weekday: "long", day: "numeric", month: "long", year: "numeric" })} · ${slot.time}</p>`;
  $("#booking").innerHTML = booking
    ? describe(booking) +
      '<span class="tag">Reserva simulada</span><br><button id="cancel">Cancelar cita</button>'
    : "<p>Sin reserva. Selecciona una fecha y una hora disponible.</p>";
  if (booking) $("#cancel").onclick = () => $("dialog").showModal();
  const candidate = { specialty, doctor, day, time };
  $("#choice").innerHTML = time
    ? '<strong class="eyebrow">Nueva selección</strong><br>' +
      describe(candidate) +
      '<button class="primary full" id="save">' +
      (booking ? "Reprogramar cita" : "Reservar cita de prueba") +
      "</button>"
    : booking
      ? "<p>Selecciona otra hora para reprogramar.</p>"
      : "";
  if (time)
    $("#save").onclick = () => {
      booking = candidate;
      time = "";
      render();
      $("#cancel").focus();
    };
}
$("dialog").onclose = () => {
  if ($("dialog").returnValue === "cancel") {
    booking = null;
    time = "";
    render();
    $("#specialty").focus();
  }
};
$("dialog").onkeydown = (e) => {
  if (e.key === "Escape") $("dialog").returnValue = "stay";
};
$("#days").onkeydown = (event) => {
  const step = { ArrowRight: 1, ArrowLeft: -1, ArrowUp: -7, ArrowDown: 7 }[
    event.key
  ];
  if (!step) return;
  event.preventDefault();
  if (day + step < 1 || day + step > 28) return;
  day += step;
  week = Math.floor((day - 1) / 7);
  time = "";
  render();
  $("#days [aria-pressed=true]").focus();
};
function move(step) {
  week += step;
  day += step * 7;
  time = "";
  render();
}
$("#prev").onclick = () => move(-1);
$("#next").onclick = () => move(1);
$("#specialty").onchange = () => {
  time = "";
  render();
};
render();
