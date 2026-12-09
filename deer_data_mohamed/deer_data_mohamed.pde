// Sleep Diary - Dear Data 100

// T = switch between bars and timeline
// R = reverse the order of the nights
// hover over a bar to see the details


Table table;
ArrayList<SleepBar> bars = new ArrayList<SleepBar>();
boolean timeline = false;
boolean reversed = false;

float left = 100;
float right = 800;
float top0 = 100;
float base = 450;
float pxPerHour = 25;

void setup() {
  size(900, 560);
  table = loadTable("sleep_data.csv", "header");

  if (table == null) {
    println("Can't find sleep_data.csv in " + dataPath(""));
    return;
  }

  int count = table.getRowCount();   // use every night in the file (5 Oct to 8 Dec)

  float w = (right - left) / count;
  int step = max(1, ceil(count / 20.0));   // only label some bars

  // make one SleepBar for each row in the file
  for (int i = 0; i < count; i++) {
    TableRow row = table.getRow(i);
    String date = row.getString(0);
    String day = row.getString(1);
    String bed = row.getString(2);
    String wake = row.getString(3);
    float hours = row.getFloat(4);
    bars.add(new SleepBar(date, day, bed, wake, hours, i, w, i % step == 0));
  }
  layoutBars();
}

// sets the x position of every bar
void layoutBars() {
  for (SleepBar b : bars) {
    int pos = b.index;
    if (reversed) pos = bars.size() - 1 - b.index;
    b.x = left + pos * b.w;
  }
}

void draw() {
  background(18, 22, 50);
  fill(255);
  textAlign(LEFT, TOP);

  if (table == null) {
    textSize(16);
    text("Can't find sleep_data.csv. Put it in a folder called data inside the sketch folder.", 40, 40);
    return;
  }

  textSize(22);
  if (timeline) text("When I slept", left, 25);
  else text("How long I slept", left, 25);

  textSize(13);
  fill(180, 185, 220);
  text(bars.size() + " nights x 3 items (bedtime, wake time, hours) = " + (bars.size() * 3) + " data items", left, 58);

  drawAxis();

  // 8 hour goal line, only on the bar view
  if (!timeline) {
    float y = base - 8 * pxPerHour;
    stroke(72, 199, 116, 150);
    line(left, y, right, y);
    noStroke();
    fill(72, 199, 116);
    textSize(12);
    textAlign(LEFT, CENTER);
    text("8h goal", right + 8, y);
  }

  // update and draw each bar, and check which one the mouse is on
  SleepBar hover = null;
  for (SleepBar b : bars) {
    b.update(timeline);
    b.display();
    if (b.isOver()) hover = b;
  }

  drawLegend();

  if (hover != null) hover.showInfo();
}

// hours on the left for bars, clock times for the timeline
void drawAxis() {
  fill(180, 185, 220);
  textSize(12);
  textAlign(RIGHT, CENTER);
  if (!timeline) {
    for (int h = 0; h <= 14; h += 2) {
      text(h + "h", left - 12, base - h * pxPerHour);
    }
  } else {
    for (int c = 21; c <= 39; c += 2) {
      text(nf(c % 24, 2) + ":00", left - 12, map(c, 21, 39, top0, base));
    }
  }
}

void drawLegend() {
  noStroke();
  textSize(12);
  textAlign(LEFT, CENTER);
  fill(72, 199, 116);  rect(left, 520, 14, 12);  fill(255);  text("8h or more", left + 22, 526);
  fill(255, 193, 59);  rect(left + 130, 520, 14, 12);  fill(255);  text("5 to 8h", left + 152, 526);
  fill(240, 82, 82);   rect(left + 230, 520, 14, 12);  fill(255);  text("under 5h", left + 252, 526);
  fill(150, 155, 190);
  textAlign(RIGHT, CENTER);
  text("T = timeline    R = reverse", right, 526);
}

void keyPressed() {
  if (key == 't' || key == 'T') {
    timeline = !timeline;
  }
  if (key == 'r' || key == 'R') {
    reversed = !reversed;
    layoutBars();
  }
}
// SleepBar class
// One SleepBar object is one night of sleep.
// It keeps the bedtime, wake time and hours slept for that night,
// works out its colour and draws itself as a bar.

class SleepBar {
  String date, day;
  String bed, wake;        // times as text e.g. "00:30"
  float hours;
  float bedHour, wakeHour; // times as numbers so they can be placed on the timeline

  int index;               // which night it is (0 is the first)
  float x, w;
  float top, bottom = 450; // where the bar is drawn right now
  boolean showLabel;

  SleepBar(String date, String day, String bed, String wake, float hours, int index, float w, boolean showLabel) {
    this.date = date;
    this.day = day;
    this.bed = bed;
    this.wake = wake;
    this.hours = hours;
    this.index = index;
    this.w = w;
    this.showLabel = showLabel;
    top = bottom;   // starts flat so it grows up

    // "23:30" becomes 23.5
    String[] p = split(bed, ':');
    bedHour = int(p[0]) + int(p[1]) / 60.0;
    if (bedHour < 18) bedHour += 24;   // after midnight, e.g. 00:30 becomes 24.5
    wakeHour = bedHour + hours;
  }

  // colour depends on how many hours were slept
  color getColour() {
    if (hours >= 8) return color(72, 199, 116);    // green
    if (hours >= 5) return color(255, 193, 59);    // amber
    return color(240, 82, 82);                     // red
  }

  // moves the bar towards its bar position or its timeline position
  void update(boolean timeline) {
    float targetTop, targetBottom;
    if (timeline) {
      targetTop = map(bedHour, 21, 39, top0, base);
      targetBottom = map(wakeHour, 21, 39, top0, base);
    } else {
      targetTop = base - hours * pxPerHour;
      targetBottom = base;
    }
    top = lerp(top, targetTop, 0.15);
    bottom = lerp(bottom, targetBottom, 0.15);
  }

  void display() {
    noStroke();
    if (isOver()) {
      fill(255, 255, 255, 50);
      rect(x - 2, top - 4, w + 2, bottom - top + 8);
    }
    fill(getColour());
    rect(x, top, w - 2, max(bottom - top, 1));

    if (showLabel) {
      fill(170, 175, 210);
      textSize(10);
      textAlign(CENTER, TOP);
      text(date.substring(0, 6), x + w / 2, base + 8);
    }
  }

  boolean isOver() {
    return mouseX > x && mouseX < x + w - 2 && mouseY > top && mouseY < bottom;
  }

  // box with the details for this night
  void showInfo() {
    float bx = constrain(mouseX + 14, 10, width - 190);
    float by = max(mouseY - 80, 10);
    noStroke();
    fill(8, 10, 28, 235);
    rect(bx, by, 180, 70, 8);
    fill(255);
    textSize(13);
    textAlign(LEFT, TOP);
    text(day + " " + date.substring(0, 6), bx + 10, by 
    
    + 8);
    fill(getColour());
    text(nf(hours, 1, 1) + " hours slept", bx + 10, by + 27);
    fill(180, 185, 220);
    text("bed " + bed + "   wake " + wake, bx + 10, by + 47);
  }
}
