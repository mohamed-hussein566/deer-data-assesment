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

Table table;                                               // the data loaded from the CSV
ArrayList<SleepBar> bars = new ArrayList<SleepBar>();      // list of all the SleepBar objects
boolean timeline = false;                                  // false = bar view, true = timeline view
boolean reversed = false;                                  // true = newest night first

float left = 100, right = 800;                             // left and right edges of the chart
float top0 = 100, base = 450;                              // top and bottom (baseline) of the chart
float pxPerHour = 25;                                      // pixels per hour in the bar view

void setup() {
  size(900, 560);
  table = loadTable("sleep_data.csv", "header");           // file must be in the sketch's data folder

  // if the file isn't found, print where Processing looked and stop
  if (table == null) {
    println("Could not find sleep_data.csv in: " + dataPath(""));
    return;
  }
  int count = table.getRowCount();                         // use every night in the file
  float w = (right - left) / count;                        // shrink the bars to fit them all
  int step = max(1, ceil(count / 20.0));                   // label only some bars so text doesn't overlap

  // one row of the table = one night = one SleepBar object
  for (int i = 0; i < count; i++) {
    TableRow row = table.getRow(i);
    bars.add(new SleepBar(row.getString(0), // date
      row.getString(1), // day
      row.getString(2), // time I went to sleep
      row.getString(3), // time I woke up
      row.getFloat(4), // hours slept
      i, w, i % step == 0));           // position, width, show a label?
  }
  layoutBars();
 void layoutBars() {
  for (SleepBar b : bars) {
    int pos = reversed ? bars.size() - 1 - b.index : b.index;
    b.x = left + pos * b.w;
  }
}
void draw() {
  background(18, 22, 50);                                  // dark night-sky background (Adapt)
  fill(255);
  textAlign(LEFT, TOP);

  // if the data didn't load, show a message instead of the chart
  if (table == null) {
    textSize(16);
    text("Could not find sleep_data.csv.\nPut it in a folder called data inside your sketch folder.", 40, 40);
    return;
  }
