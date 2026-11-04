void setup(){
  size(800,600);
}

void draw() {
  background(15,20,45);
  
  fill(255);
  textSize(40);
  textAlign(CENTER, TOP);
  
  text("sleep data", width/2,30);
}


// method to calculate the size of the cirlce
float calculateCircleSize(float hours) {
  return hours * 10;
}
