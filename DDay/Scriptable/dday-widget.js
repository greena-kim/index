// 디데이 위젯 (Scriptable)
// 위젯 파라미터 형식:  제목|날짜|이모지|색상|옵션
//   예) 제주 여행|2027-03-15|✈️|sky
//       엄마 생일|1965-05-08|🎂|coral|매년
//       사귄 날|2026-02-14|💖|lavender|기념일
// 색상: coral, sky, mint, lavender, lemon, night
// 옵션: (비움) D-N / 매년 = 매년 반복 / 기념일 = 시작일을 1일로

const THEMES = {
  coral: ["#FF8C78", "#FF617A"],
  sky: ["#6BBAFF", "#4A78FA"],
  mint: ["#66DEB3", "#29AB9E"],
  lavender: ["#BD99FF", "#8761ED"],
  lemon: ["#FFD959", "#FFA33D"],
  night: ["#383D52", "#141724"],
};
const WEEK = "일월화수목금토";

const raw = (args.widgetParameter || "새해|2027-01-01|🎉|lavender").trim();
const parts = raw.split("|").map((s) => s.trim());
const title = parts[0] || "디데이";
const dateStr = parts[1] || "";
const emoji = parts[2] || "📅";
const colors = THEMES[(parts[3] || "").toLowerCase()] || THEMES.coral;
const option = parts[4] || "";
const yearly = option.includes("매년") || option.toLowerCase() === "yearly";
const countUp = option.includes("기념") || option.toLowerCase() === "anniv";

const family = config.widgetFamily || "small";
const isAccessory = family.startsWith("accessory");
const w = new ListWidget();

const m = dateStr.match(/^(\d{4})\D(\d{1,2})\D(\d{1,2})$/);
if (!m) {
  const t = w.addText("파라미터를 확인하세요\n제목|2027-03-15|이모지|색상");
  t.font = Font.systemFont(12);
  finish();
} else {
  const today = new Date();
  today.setHours(0, 0, 0, 0);
  let target = new Date(+m[1], +m[2] - 1, +m[3]);
  if (yearly && !countUp) {
    target = new Date(today.getFullYear(), +m[2] - 1, +m[3]);
    if (target < today) target = new Date(today.getFullYear() + 1, +m[2] - 1, +m[3]);
  }
  const diff = Math.round((target - today) / 86400000);
  let label;
  if (diff > 0) label = `D-${diff}`;
  else if (countUp) label = `${-diff + 1}일`;
  else label = diff === 0 ? "D-Day" : `D+${-diff}`;
  const dateText = `${target.getFullYear()}.${target.getMonth() + 1}.${target.getDate()} (${WEEK[target.getDay()]})`;

  build(label, dateText);
  finish();
}

function text(parent, str, font, opts = {}) {
  const t = parent.addText(str);
  t.font = font;
  if (!isAccessory) t.textColor = Color.white();
  t.lineLimit = 1;
  t.minimumScaleFactor = opts.scale || 0.6;
  if (opts.opacity) t.textOpacity = opts.opacity;
  return t;
}

function build(label, dateText) {
  if (family === "accessoryInline") {
    w.addText(`${emoji} ${title} ${label}`);
    return;
  }
  if (family === "accessoryCircular") {
    w.addAccessoryWidgetBackground = true;
    const s = w.addStack();
    s.layoutVertically();
    s.centerAlignContent();
    const a = s.addStack(); a.addSpacer(); text(a, emoji, Font.systemFont(12)); a.addSpacer();
    const b = s.addStack(); b.addSpacer(); text(b, label, Font.heavyRoundedSystemFont(14), { scale: 0.4 }); b.addSpacer();
    return;
  }
  if (family === "accessoryRectangular") {
    text(w, `${emoji} ${title}`, Font.semiboldSystemFont(14));
    text(w, label, Font.heavyRoundedSystemFont(22));
    text(w, dateText, Font.systemFont(11), { opacity: 0.8 });
    return;
  }

  const g = new LinearGradient();
  g.colors = colors.map((c) => new Color(c));
  g.locations = [0, 1];
  g.startPoint = new Point(0, 0);
  g.endPoint = new Point(1, 1);
  w.backgroundGradient = g;
  w.setPadding(16, 16, 16, 16);

  if (family === "medium" || family === "large") {
    const row = w.addStack();
    row.centerAlignContent();
    const left = row.addStack();
    left.layoutVertically();
    text(left, emoji, Font.systemFont(34));
    left.addSpacer(10);
    text(left, title, Font.boldSystemFont(18));
    left.addSpacer(2);
    text(left, dateText, Font.systemFont(12), { opacity: 0.85 });
    row.addSpacer();
    text(row, label, Font.heavyRoundedSystemFont(46), { scale: 0.4 });
    return;
  }

  // small
  text(w, emoji, Font.systemFont(28));
  w.addSpacer();
  text(w, title, Font.boldSystemFont(14));
  text(w, label, Font.heavyRoundedSystemFont(34), { scale: 0.4 });
  text(w, dateText, Font.systemFont(11), { opacity: 0.85 });
}

function finish() {
  // 다음 자정에 새로고침
  const next = new Date();
  next.setHours(24, 0, 5, 0);
  w.refreshAfterDate = next;
  if (config.runsInWidget) Script.setWidget(w);
  else w.presentSmall();
  Script.complete();
}
