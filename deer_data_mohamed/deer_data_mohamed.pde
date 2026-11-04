float[] sleepHours = {8,7,9, 8.5,8.5};

void setup(){
  size(800,600);
}

void draw() {
  background(15,20,45);
  
  fill(255);
  textSize(40);
  textAlign(CENTER, TOP);
  text("sleep data", width/2,30);

//draw sleep circle
 for (int i = 0; i < sleepHours.length; i++) {  // for loop repates value ion the array
   float circleSize = calculateCircleSize(sleepHours[i]);   // calculate circle size using the currrent sleep values
   
   if(sleepHours[i] >= 8) {
     fill(8,200, 150);
   } else {
     fill(100,140,255);
   }
   
   ellipse(120 + i * 140, 300, circleSize, circleSize);
 }
}

// method to calculate the size of the cirlce
float calculateCircleSize(float hours) {
  return hours * 10;
}
