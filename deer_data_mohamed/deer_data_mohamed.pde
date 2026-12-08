// SLEEP DIARY - Dear Data 100 / #CreativeCoding
// Shows my sleep each night, loaded from data/sleep_data.csv.
// Each night records 3 data items: time I went to sleep, time I woke up, hours slept.

// Controls: T = switch between bar view and timeline view
//           R = reverse the order of the nights
//           hover over a bar to see its details
// SCAMPER
// Substitute : plain bars replaced with traffic-light colours (green 8h+, amber 5-8h, red under 5h)
// Combine    : the bar view (how long) and the timeline view (when) combined in one chart,
//              plus an 8-hour goal line
// Adapt      : adapted a night-sky theme because the data is about night-time
// Modify     : bars grow upwards when the sketch starts and change shape between views
// Put to another use : the goal line puts the data to another use as a sleep-target check
// Eliminate  : gridlines and number labels removed - details only appear when you hover
// Reverse    : press R to reverse the direction of time

// SLEEPBAR CLASS
// One SleepBar object = one night of sleep.
// It stores three data items (bedtime, wake time, hours slept),
// works out its own colour, and draws itself as a bar.

class SleepBar {
  // ---------- the data this object stores ----------
  String date, day;            // e.g. "05 Oct 2026" and "Monday"
  String bed, wake;            // times as text, e.g. "00:30" and "08:00"
  float hours;                 // hours slept
  float bedHour, wakeHour;     // times as numbers on one scale (00:30 -> 24.5)

  // ---------- display information ----------
  int index;                   // which night this is (0 = first)
  float x, w;                  // position and width on screen
  float top, bottom = 450;     // where the bar is drawn right now
  boolean showLabel;           // draw a date label under this bar?

  // constructor: runs when a new SleepBar is created
  SleepBar(String date, String day, String bed, String wake, float hours, int index, float w, boolean showLabel) {
    this.date = date;
    this.day = day;
    this.bed = bed;
    this.wake = wake;
    this.hours = hours;
    this.index = index;
    this.w = w;
    this.showLabel = showLabel;
    top = bottom;                                  // start flat so the bar can grow upwards

    // turn the bedtime text into a number: "23:30" -> 23.5
    String[] p = split(bed, ':');
    bedHour = int(p[0]) + int(p[1]) / 60.0;
    if (bedHour < 18) bedHour += 24;               // after midnight counts as the next day: 00:30 -> 24.5
    wakeHour = bedHour + hours;                    // wake time = bedtime + hours slept
  }

  // choose the colour from the hours slept (Substitute)
  color getColour() {
    if (hours >= 8) return color(72, 199, 116);    // green: 8h or more
    if (hours >= 5) return color(255, 193, 59);    // amber: 5 to 8h
    return color(240, 82, 82);                     // red: under 5h
  }

  // move the bar towards where it should be (Modify)
  void update(boolean timeline) {
    float targetTop, targetBottom;
    if (timeline) {
      targetTop = map(bedHour, 21, 39, top0, base);     // bar starts at bedtime...
      targetBottom = map(wakeHour, 21, 39, top0, base); // ...and ends at wake-up time
    } else {
      targetTop = base - hours * pxPerHour;             // bar height = hours slept
      targetBottom = base;
    }
    top = lerp(top, targetTop, 0.15);                   // glide smoothly towards the target
    bottom = lerp(bottom, targetBottom, 0.15);
  }

  // draw the bar and its date label
  void display() {
    noStroke();
    if (isOver()) {
      fill(255, 255, 255, 50);                          // highlight the bar under the mouse
      rect(x - 2, top - 4, w + 2, bottom - top + 8);
    }
    fill(getColour());
    rect(x, top, w - 2, max(bottom - top, 1));

    if (showLabel) {
      fill(170, 175, 210);
      textSize(10);
      textAlign(CENTER, TOP);
      text(date.substring(0, 6), x + w / 2, base + 8);  // e.g. "05 Oct"
    }
  }
 
  // is the mouse over this bar?
  boolean isOver() {
    return mouseX > x && mouseX < x + w - 2 && mouseY > top && mouseY < bottom;
  }

  // details box shown on hover (Eliminate: details only when asked for)
  void showInfo() {
    float bx = constrain(mouseX + 14, 10, width - 190);
    float by = max(mouseY - 80, 10);
    noStroke();
    fill(8, 10, 28, 235);
    rect(bx, by, 180, 70, 8);
    fill(255);
    textSize(13);
    textAlign(LEFT, TOP);
    text(day + " " + date.substring(0, 6), bx + 10, by + 8);
    fill(getColour());
    text(nf(hours, 1, 1) + " hours slept", bx + 10, by + 27);
    fill(180, 185, 220);
    text("bed " + bed + "   wake " + wake, bx + 10, by + 47);
  }
}
