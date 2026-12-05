// Basic sleep bar chart - loaded from the CSV file
Table table;
ArrayList<SleepBar> bars = new ArrayList<SleepBar>();

void setup() {
  size(900, 550);
  table = loadTable("sleep_data.csv", "header");   // file must be in the sketch's data folder

  if (table == null) {
    println("Could not find sleep_data.csv in: " + dataPath(""));
    return;
  }

  int count = min(12, table.getRowCount());          // only use the first 12 nights
  float barWidth = 700.0 / count;
  for (int i = 0; i < count; i++) {
    TableRow row = table.getRow(i);
    String label = row.getString(0).substring(0, 6);   // e.g. "05 Oct"
    float hours = row.getFloat(4);                     // 5th column = hours slept
    bars.add(new SleepBar(100 + i * barWidth, barWidth - 6, hours, label));
  }
}

void draw() {
  background(20, 24, 50);
  fill(255);
  textAlign(LEFT, TOP);

  if (table == null) {
    textSize(16);
    text("Could not find sleep_data.csv.\nPut it in a folder called data inside your sketch folder.", 40, 40);
    return;
  }

  textSize(22);
  text("Hours of sleep per night", 100, 30);

  textSize(12);
  textAlign(RIGHT, CENTER);
  for (int h = 0; h <= 14; h += 2) {
    text(h + "h", 85, 450 - h * 25);
  }

  for (SleepBar b : bars) {
    b.display();
  }
}

class SleepBar {
  float x, w, hours;
  String label;

  SleepBar(float x, float w, float hours, String label) {
    this.x = x;
    this.w = w;
    this.hours = hours;
    this.label = label;
  }

  color getColour() {
    if (hours >= 8) return color(72, 199, 116);   // green: 8h or more
    if (hours >= 5) return color(255, 193, 59);   // amber: 5 to 8h
    return color(240, 82, 82);                    // red: under 5h
  }

  void display() {
    float h = hours * 25;
    noStroke();
    fill(getColour());
    rect(x, 450 - h, w, h);

    fill(255);
    textSize(11);
    textAlign(CENTER, TOP);
    text(label, x + w / 2, 458);
  }
}
