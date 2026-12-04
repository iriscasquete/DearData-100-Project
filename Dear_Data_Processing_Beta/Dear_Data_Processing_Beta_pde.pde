
//100 Journeys, 100 Experiences

//Display scaling
static {
  System.setProperty("sun.java2d.uiScale", "1.0");
}

//journeys csv
Table journeys;

//journey objects
ArrayList<Journey> journeyObjects = new ArrayList<Journey>();
boolean[] validRows;

//arrays

//Transport names
String[] transportTypes = {
  "DLR", "NORTHERN", "BUS", "ELIZABETH",
  "CENTRAL", "HAMMERSMITH", "JUBILEE",
  "BAKERLOO", "VICTORIA", "GATWICK EXPRESS"
};
int[] transportCounts = new int[transportTypes.length];

//Time periods
String[] timePeriods = {
  "Morning", "Afternoon", "Evening", "Night"
};
int[] timeCounts = new int[timePeriods.length];

//Crowding levels
String[] levels = {
  "1 Empty", "2 Quiet", "3 Busy",
  "4 Crowded", "5 Packed"
};
int[] crowdingCounts = new int[5];

//Feelings Types
String[] feelingTypes = {
  "Comfortable", "Neutral", "Uncomfortable",
  "Stressed", "Tired", "Unwell", "Happy"
};
int[] feelingCounts = new int[feelingTypes.length];
int[] feelingOrder = new int[feelingTypes.length];

//Transport colours
color[] transportColours = {
  color(0, 170, 183),    //DLR
  color(0, 0, 0),        //NORTHERN
  color(122, 31, 43),    //BUS
  color(105, 57, 153),    //ELIZABETH
  color(227, 32, 23),    //CENTRAL
  color(244, 169, 190),   //HAMMERSMITH
  color(160, 165, 169),   //JUBILEE
  color(179, 98, 5),     //BAKERLOO
  color(0, 160, 226),    //VICTORIA
  color(146, 39, 143)    //GATWICK EXPRESS
};

//Character colour
color characterColour = color(89, 107, 62);

//Navigation
String[] modes = {
  "All Journeys", "Transport Type",
  "Time Period", "Crowding Level",
  "Feelings", "Statistics Dashboard"
};

//Images
PImage trainFill;
PImage trainOutline;
PImage passengerNormal;
PImage passengerHandsUp;

PImage[] backgrounds = new PImage[4];
PImage[] faces = new PImage[7];

//Image names
String[] backgroundNames = {
  "morning", "evening", "afternoon", "night"
};

String[] faceNames = {
  "comfy", "neutral", "uncomfy",
  "stressed", "tired", "unwell", "happy"
};

//Cropped images
PImage[] timeWindows = new PImage[4];
PImage[] faceCrops = new PImage[7];

PImage characterHead;
PImage trainInterior;

//Window
float windowX = 24;
float windowY = 9;
float windowW = 72;
float windowH = 34;

//Interior crop
float interiorX = 23;
float interiorY = 8;
float interiorW = 74;
float interiorH = 30;

//Face crop
float headX = 48;
float headY = 9;
float headW = 24;
float headH = 19;

//Passenger position
float passengerDX = 0;
float passengerDY = 0;

float faceDX = 0;
float faceDY = 0;

//Wheels and railway
float[] wheelPositions = {12, 25, 95, 108};

float wheelY = 55;
float wheelSize = 10;
float trackY = 60;
float wheelSpeed = 0.80;

//Transport label
float labelX = 60;
float labelY = 45.5;
float labelSize = 6.5;

//Transport count
float countX = 60;
float countY = 28;
float countSize = 30;

//Layout
float screenScale;
float vehicleScale = 1;

int mode = 0;
int columns;
int rows;
int skippedRows = 0;

String loadMessage = "";

//Interaction
Journey hoveredJourney;
Journey selectedJourney;


void setup() {
  fullScreen();
  pixelDensity(1);
  smooth();

  background(250);
  frameRate(60);

  textFont(createFont("Arial", 24));
  textAlign(CENTER, CENTER);

  screenScale = min(width/2560.0, height/1440.0);

  //Read csv
  journeys = loadTable("journeys.csv", "header");

  loadImages();
  loadData();

  if (journeys != null && validRows != null) {
    countData();
  }

  if (loadMessage.length() == 0) {
    cropImages();
    sortFeelings();
    arrangeAllJourneys();
  }

  println("Screen size:", width, height);
  println("Total observations:", journeyObjects.size());
}


void draw() {
  background(245, 240, 230);

  drawHeader();

  if (loadMessage.length() > 0) {
    fill(40);
    textAlign(LEFT, TOP);
    textSize(20*screenScale);
    text(loadMessage, 30, 100, width-60, height-150);
    return;
  }

  hoveredJourney = null;

  //Navigation
  if (mode == 0) {
    drawAllJourneys();
  } else if (mode == 1) {
    drawTransportView();
  } else if (mode == 2) {
    drawTimeView();
  } else if (mode == 3) {
    drawCrowdingView();
  } else if (mode == 4) {
    drawFeelingView();
  } else if (mode == 5) {
    drawDashboard();
  }
}


//Load images
void loadImages() {

  //Train
  trainFill = loadAsset("train/train_fill.png");
  trainOutline = loadAsset("train/train_outline.png");

  //Passenger
  passengerNormal = loadAsset("passenger/passenger_normal.png");
  passengerHandsUp = loadAsset("passenger/passenger_hands_up.png");

  //Time periods
  for (int i = 0; i < backgroundNames.length; i++) {
    backgrounds[i] = loadAsset(
      "time_period/" + backgroundNames[i] + ".png"
    );
  }

  //Feelings
  for (int i = 0; i < faceNames.length; i++) {
    faces[i] = loadAsset(
      "feelings/" + faceNames[i] + ".png"
    );
  }
}


//Image validation
PImage loadAsset(String fileName) {

  PImage img = loadImage(fileName);

  if (img == null) {
    loadMessage += "Missing image: " + fileName + "\n";
  } else {
    println(fileName, img.width, img.height);
  }

  return img;
}


//Image crop
PImage cropImage(PImage img,
  float x, float y, float w, float h) {

  int cropX = int(x/120 * img.width);
  int cropY = int(y/60 * img.height);
  int cropW = int(w/120 * img.width);
  int cropH = int(h/60 * img.height);

  return img.get(cropX, cropY, cropW, cropH);
}


//Crop images
void cropImages() {

  //Time period windows
  for (int i = 0; i < backgrounds.length; i++) {
    timeWindows[i] = cropImage(
      backgrounds[i], 29, 9, 62, 17
    );
  }

  //Train interior
  trainInterior = cropImage(
    trainOutline, interiorX, interiorY,
    interiorW, interiorH
  );

  //Character head
  characterHead = cropImage(
    passengerNormal, headX, headY, headW, headH
  );

  //Facial expressions
  for (int i = 0; i < faces.length; i++) {
    faceCrops[i] = cropImage(
      faces[i], headX, headY, headW, headH
    );
  }
}


//Read journey data
void loadData() {

  if (journeys == null) {
    loadMessage += "Cannot load journeys.csv\n";
    return;
  }

  if (journeys.getColumnCount() < 8) {
    loadMessage += "Check CSV columns.\n";
    return;
  }

  validRows = new boolean[journeys.getRowCount()];

  println("CSV rows:", journeys.getRowCount());

  if (journeys.getRowCount() > 0) {
    println("First Transport:", journeys.getString(0, 4));
    println("First Feeling:", journeys.getString(0, 7));
  }

  for (int i = 0; i < journeys.getRowCount(); i++) {

    String transport = cleanText(journeys.getString(i, 4));
    String period = cleanText(journeys.getString(i, 5));
    String crowding = cleanText(journeys.getString(i, 6));
    String feeling = cleanText(journeys.getString(i, 7));

    //Empty rows
    if (transport.length() == 0 &&
        period.length() == 0 &&
        crowding.length() == 0 &&
        feeling.length() == 0) {
      continue;
    }

    //Category indexes
    int t = findIndex(transportName(transport), transportTypes);
    int p = findIndex(period, timePeriods);
    int f = findIndex(feeling, feelingTypes);

    int c = 0;

    if (crowding.length() > 0) {
      String firstNumber = crowding.substring(0, 1);
      c = int(firstNumber);
    }

    //Valid observations
    if (t >= 0 && p >= 0 && f >= 0 && c >= 1 && c <= 5) {

      int id = int(cleanText(journeys.getString(i, 0)));

      if (id <= 0) {
        id = i+1;
      }

      Journey j = new Journey(id, t, p, c, f);
      journeyObjects.add(j);

      validRows[i] = true;

    } else {
      skippedRows++;
      println("Skipped row:", i+2);
    }
  }

  if (journeyObjects.size() == 0) {
    loadMessage += "No complete journeys found.\n";
  }
}


//Remove spaces
String cleanText(String s) {

  if (s == null) {
    return "";
  }

  return s.trim();
}


//Transport names
String transportName(String transport) {

  if (transport.equalsIgnoreCase("HAMMERSMITH & CITY") ||
      transport.equalsIgnoreCase("HAMMERSMITH AND CITY")) {
    transport = "HAMMERSMITH";
  }

  if (transport.equalsIgnoreCase("GATWICK EXP")) {
    transport = "GATWICK EXPRESS";
  }

  return transport;
}


//Find category index
int findIndex(String value, String[] names) {

  for (int i = 0; i < names.length; i++) {
    if (value.equalsIgnoreCase(names[i])) {
      return i;
    }
  }

  return -1;
}


//Count observations
void countData() {

  //Transports counting
  for (int i = 0; i < journeys.getRowCount(); i++) {

    if (validRows[i]) {

      String transport = cleanText(journeys.getString(i, 4));
      transport = transportName(transport);

      for (int j = 0; j < transportTypes.length; j++) {
        if (transport.equalsIgnoreCase(transportTypes[j])) {
          transportCounts[j]++;
        }
      }
    }
  }

  //Print transport types
  for (int j = 0; j < transportTypes.length; j++) {
    println(transportTypes[j] + ":" + transportCounts[j]);
  }

  //Count journeys for each time period
  for (int i = 0; i < journeys.getRowCount(); i++) {

    if (validRows[i]) {

      String period = journeys.getString(i, 5).trim();

      for (int j = 0; j < timePeriods.length; j++) {
        if (period.equalsIgnoreCase(timePeriods[j])) {
          timeCounts[j]++;
        }
      }
    }
  }

  //Print time periods
  for (int j = 0; j < timePeriods.length; j++) {
    println(timePeriods[j] + ":" + timeCounts[j]);
  }

  //Count journeys by crowding level
  for (int i = 0; i < journeys.getRowCount(); i++) {

    if (validRows[i]) {

      String crowding = journeys.getString(i, 6).trim();

      if (crowding.length() > 0) {

        String firstNumber = crowding.substring(0, 1);
        int level = int(firstNumber);

        if (level >= 1 && level <= 5) {
          crowdingCounts[level-1]++;
        }
      }
    }
  }

  //Print crowding level
  for (int i = 0; i < crowdingCounts.length; i++) {
    println("Crowding Level " + (i+1) + ":" + crowdingCounts[i]);
  }

  //Count feelings
  for (int i = 0; i < journeys.getRowCount(); i++) {

    if (validRows[i]) {

      String feeling = journeys.getString(i, 7).trim();

      for (int j = 0; j < feelingTypes.length; j++) {
        if (feeling.equalsIgnoreCase(feelingTypes[j])) {
          feelingCounts[j]++;
        }
      }
    }
  }

  //Print feelings
  for (int j = 0; j < feelingTypes.length; j++) {
    println(feelingTypes[j] + ":" + feelingCounts[j]);
  }
}


//Feelings by frequency
void sortFeelings() {

  for (int i = 0; i < feelingOrder.length; i++) {
    feelingOrder[i] = i;
  }

  for (int i = 0; i < feelingOrder.length; i++) {

    for (int j = i+1; j < feelingOrder.length; j++) {

      if (feelingCounts[feelingOrder[j]] >
          feelingCounts[feelingOrder[i]]) {

        int temp = feelingOrder[i];
        feelingOrder[i] = feelingOrder[j];
        feelingOrder[j] = temp;
      }
    }
  }
}


//Number of columns
int findColumns(int total, float w, float h) {

  int best = 1;
  float bestSize = 0;

  for (int c = 1; c <= total; c++) {

    int totalRows = ceil(total/float(c));

    float cellW = w/c;
    float cellH = h/totalRows;

    float s = min(cellW/121, cellH/69);

    if (s > bestSize) {
      bestSize = s;
      best = c;
    }
  }

  return best;
}


//All journeys layout
void arrangeAllJourneys() {

  int total = journeyObjects.size();

  if (total == 0) {
    return;
  }

  float top = 75*screenScale;
  float margin = 12*screenScale;

  float availableW = width-margin*2;
  float availableH = height-top-30*screenScale;

  columns = findColumns(total, availableW, availableH);
  rows = ceil(total/float(columns));

  float cellW = availableW/columns;
  float cellH = availableH/rows;

  vehicleScale = min(cellW/121, cellH/69);

  float step = 121*vehicleScale;

  for (int i = 0; i < total; i++) {

    Journey j = journeyObjects.get(i);

    int row = i/columns;
    int col = i%columns;

    int itemsInRow = min(columns, total-row*columns);

    float left = (width-itemsInRow*step)/2;

    j.x = left + col*step;
    j.y = top + row*cellH + (cellH-68*vehicleScale)/2;
  }

  println("Columns:", columns);
  println("Rows:", rows);
}


//All journeys visualisation
void drawAllJourneys() {

  drawTracks();

  for (Journey j : journeyObjects) {

    if (j.isMouseIn() && selectedJourney == null) {
      hoveredJourney = j;
    }

    j.display(j.x, j.y, vehicleScale, true);
  }

  //Enlarged journey
  if (selectedJourney != null) {
    drawExpanded(selectedJourney);
  }
}


//Journey class
class Journey {

  int id;
  int transport;
  int period;
  int crowding;
  int feeling;

  float x, y;

  //Constructor
  Journey(int i, int t, int p, int c, int f) {

    id = i;
    transport = t;
    period = p;
    crowding = c;
    feeling = f;
  }

  //Mouse position
  boolean isMouseIn() {

    if (mouseX >= x &&
        mouseX <= x+120*vehicleScale &&
        mouseY >= y &&
        mouseY <= y+68*vehicleScale) {

      return true;
    }

    return false;
  }

  //Display
  void display(float px, float py, float s, boolean showID) {

    pushMatrix();
    pushStyle();

    translate(px, py);
    scale(s);

    if (showID == false) {
      drawTrack(0, 120, trackY);
    }

    drawTrain(transport, period, crowding, feeling);

    //Journey ID
    if (showID) {
      fill(100);
      textAlign(CENTER, CENTER);
      textSize(8);
      text(nf(id, 3), 60, 66);
    }

    popStyle();
    popMatrix();
  }
}


//Train body
void drawTrainBody(int t) {

  imageMode(CORNER);

  //Transport colour
  tint(transportColours[t]);
  image(trainFill, 0, 0, 120, 60);
  noTint();

  //Label background
  noStroke();
  fill(255);
  rect(36, 41, 48, 8);

  //Train outline and seats
  image(trainOutline, 0, 0, 120, 60);
}


//Train
void drawTrain(int t, int p, int c, int f) {

  imageMode(CORNER);
  noTint();

  //Time period background
  image(backgrounds[p], 0, 0, 120, 60);

  drawTrainBody(t);
  drawPassengers(c, f);
  drawTransportName(t);
  drawWheels();

  //Carriage connections
  stroke(65);
  strokeWeight(1.5);

  line(0, 51, 2, 51);
  line(118, 51, 120, 51);
}


//Transport name
void drawTransportName(int t) {

  fill(25);
  textAlign(CENTER, CENTER);
  textSize(labelSize);

  if (transportTypes[t].length() > 10) {
    textSize(5);
  }

  text(transportTypes[t], labelX, labelY);
}


//Passengers
void drawPassengers(int crowding, int feeling) {

  pushStyle();

  imageMode(CORNER);
  noTint();

  float cx = windowX + windowW/2;
  float baseY = 37.5;

  //Quiet
  if (crowding == 2) {
    drawExtraPassenger(cx-20, baseY, 0.65);

  //Busy
  } else if (crowding == 3) {

    drawExtraPassenger(cx-20, baseY, 0.76);
    drawExtraPassenger(cx+20, baseY, 0.76);

  //Crowded
  } else if (crowding == 4) {

    drawExtraPassenger(cx-10, baseY-3, 0.78);
    drawExtraPassenger(cx-23, baseY, 0.82);
    drawExtraPassenger(cx+23, baseY, 0.82);

  //Packed
  } else if (crowding == 5) {

    //Back passengers
    drawExtraPassenger(cx-12, baseY-4, 0.78);
    drawExtraPassenger(cx+12, baseY-4, 0.78);

    //Front passengers
    drawExtraPassenger(cx-24, baseY, 0.85);
    drawExtraPassenger(cx+24, baseY, 0.85);
  }

  //Main passenger
  PImage passenger = passengerNormal;

  if (crowding == 5) {
    passenger = passengerHandsUp;
  }

  //Character position
  pushMatrix();

  translate(passengerDX, passengerDY);

  image(passenger, 0, 0, 120, 60);
  image(faces[feeling], faceDX, faceDY, 120, 60);

  popMatrix();

  //Glass reflections
  if (crowding == 5) {

    stroke(255, 120);
    strokeWeight(0.6);

    line(windowX+4, windowY+13,
      windowX+11, windowY+6);

    line(windowX+windowW-13, baseY-3,
      windowX+windowW-5, baseY-11);
  }

  popStyle();
}


//Secondary passenger
void drawExtraPassenger(float x, float y, float s) {

  pushMatrix();
  pushStyle();

  translate(x, y);
  scale(s);

  rectMode(CORNER);
  ellipseMode(CENTER);

  stroke(100, 100, 108);
  strokeWeight(0.7);

  //Body
  fill(150, 153, 160);
  rect(-9, -13, 18, 13, 3);

  //Arms
  fill(139, 142, 150);
  rect(-12, -12, 4, 12, 2);
  rect(8, -12, 4, 12, 2);

  //Neck
  fill(170);
  rect(-2.5, -17, 5, 5);

  //Head
  fill(190, 190, 197);
  rect(-7, -28, 14, 13, 3);

  //Ears
  rect(-9, -24, 2, 5, 1);
  rect(7, -24, 2, 5, 1);

  //Hair
  noStroke();
  fill(115, 117, 124);
  rect(-7, -28, 14, 4, 2);

  //Eyes
  fill(75);
  circle(-3, -22, 1.6);
  circle(3, -22, 1.6);

  //Mouth
  stroke(90);
  strokeWeight(0.7);
  line(-2.5, -18, 2.5, -18);

  popStyle();
  popMatrix();
}


//Train wheels
void drawWheels() {

  for (int i = 0; i < wheelPositions.length; i++) {
    drawWheel(wheelPositions[i], wheelY, wheelSize);
  }
}


//Animated wheel
void drawWheel(float x, float y, float d) {

  pushMatrix();
  pushStyle();

  translate(x, y);
  rotate(frameCount*wheelSpeed);

  stroke(65);
  strokeWeight(0.8);

  fill(53);
  circle(0, 0, d);

  //Wheel rim
  noFill();
  stroke(95);
  circle(0, 0, d*0.83);

  //Spokes
  stroke(170);
  strokeWeight(0.8);

  for (int i = 0; i < 5; i++) {
    line(0, 0, d*0.35, 0);
    rotate(TWO_PI/5);
  }

  //Wheel centre
  noStroke();
  fill(204);
  circle(0, 0, 2.5);

  popStyle();
  popMatrix();
}


//Railway tracks
void drawTracks() {

  int total = journeyObjects.size();

  //Track for each row
  for (int i = 0; i < total; i += columns) {

    Journey first = journeyObjects.get(i);

    int lastIndex = min(i+columns-1, total-1);
    Journey last = journeyObjects.get(lastIndex);

    float trackWidth = (last.x-first.x)/vehicleScale + 120;

    pushMatrix();

    translate(first.x, first.y);
    scale(vehicleScale);

    drawTrack(0, trackWidth, trackY);

    popMatrix();
  }
}


//Railway lines
void drawTrack(float x1, float x2, float y) {

  pushStyle();

  stroke(150, 145, 140);
  strokeWeight(0.8);

  line(x1, y, x2, y);
  line(x1, y+3, x2, y+3);

  //Sleepers
  for (float x = x1; x < x2; x += 12) {
    line(x, y-1, x, y+4);
  }

  popStyle();
}


//View title
void drawViewTitle(String title) {

  fill(35);
  textAlign(CENTER, CENTER);
  textSize(38*screenScale);

  text(title, width/2, 115*screenScale);
}


//Transport type view
void drawTransportView() {

  drawViewTitle("Transport Type");

  int total = transportTypes.length;
  int cols = 4;
  int totalRows = ceil(total/float(cols));

  float margin = 45*screenScale;
  float top = 170*screenScale;

  float availableW = width-margin*2;
  float availableH = height-top-50*screenScale;

  float cellW = availableW/cols;
  float cellH = availableH/totalRows;

  float s = min(cellW/130, cellH/72);

  for (int i = 0; i < total; i++) {

    int row = i/cols;
    int col = i%cols;

    int itemsInRow = min(cols, total-row*cols);

    float left = (width-itemsInRow*cellW)/2;

    float x = left+col*cellW+(cellW-120*s)/2;
    float y = top+row*cellH+(cellH-64*s)/2;

    pushMatrix();
    pushStyle();

    translate(x, y);
    scale(s);

    drawTransportSummary(i);

    popStyle();
    popMatrix();
  }
}


//Transport summary
void drawTransportSummary(int t) {

  //Neutral window
  noStroke();
  fill(210, 216, 217);

  rect(windowX, windowY, windowW, windowH);

  drawTrainBody(t);

  //Number circle
  stroke(50);
  strokeWeight(0.4);
  fill(255);

  circle(countX, countY, countSize);

  //Number of journeys
  fill(35);
  textAlign(CENTER, CENTER);
  textSize(12);

  text(transportCounts[t], countX, countY);

  drawTransportName(t);
  drawTrack(0, 120, trackY);
  drawWheels();
}


//Time period view
void drawTimeView() {

  drawViewTitle("Time Period");

  float s = screenScale;

  float margin = 110*s;
  float gap = 80*s;
  float top = 190*s;

  float cellW = (width-margin*2-gap)/2;
  float cellH = (height-top-80*s-gap)/2;

  for (int i = 0; i < timePeriods.length; i++) {

    int row = i/2;
    int col = i%2;

    float x = margin+col*(cellW+gap);
    float y = top+row*(cellH+gap);

    drawTimeWindow(i, x, y, cellW, cellH);
  }
}


//Time period window
void drawTimeWindow(int p,
  float x, float y, float w, float h) {

  pushStyle();

  float s = screenScale;

  float imageW = w-20*s;
  float imageH = h-70*s;

  PImage img = timeWindows[p];

  float imageScale = min(
    imageW/img.width,
    imageH/img.height
  );

  imageW = img.width*imageScale;
  imageH = img.height*imageScale;

  float imageX = x+(w-imageW)/2;
  float imageY = y+(h-70*s-imageH)/2;

  //Window frame
  stroke(35);
  strokeWeight(5*s);
  fill(250, 248, 240);

  rect(imageX-8*s, imageY-8*s,
    imageW+16*s, imageH+16*s, 7*s);

  //Time period image
  imageMode(CORNER);
  noTint();

  image(img, imageX, imageY, imageW, imageH);

  //Number circle
  float circleX = imageX+imageW-65*s;
  float circleY = imageY+65*s;

  stroke(50);
  strokeWeight(1.5*s);
  fill(255);

  circle(circleX, circleY, 90*s);

  fill(35);
  textAlign(CENTER, CENTER);
  textSize(40*s);

  text(timeCounts[p], circleX, circleY);

  //Time period name
  textSize(32*s);

  text(timePeriods[p], x+w/2, y+h-20*s);

  popStyle();
}


//Crowding level view
void drawCrowdingView() {

  drawViewTitle("Crowding Level");

  float s = screenScale;

  float margin = 80*s;
  float gap = 55*s;
  float top = 190*s;

  float cellW = (width-margin*2-gap*2)/3;
  float cellH = (height-top-55*s-gap)/2;

  for (int i = 0; i < levels.length; i++) {

    int row = i/3;
    int col = i%3;

    int itemsInRow = min(3, levels.length-row*3);

    float left =
      (width-itemsInRow*cellW-(itemsInRow-1)*gap)/2;

    float x = left+col*(cellW+gap);
    float y = top+row*(cellH+gap);

    drawCrowdingScene(i, x, y, cellW, cellH);
  }
}


//Crowding scene
void drawCrowdingScene(int level,
  float x, float y, float w, float h) {

  pushStyle();

  float s = screenScale;

  float sceneScale = min(
    (w-20*s)/interiorW,
    (h-115*s)/interiorH
  );

  float sceneW = interiorW*sceneScale;
  float sceneH = interiorH*sceneScale;

  float sceneX = x+(w-sceneW)/2;
  float sceneY = y+(h-115*s-sceneH)/2;

  //Interior frame
  fill(250, 248, 240);
  stroke(35);
  strokeWeight(3*s);

  rect(sceneX-4*s, sceneY-4*s,
    sceneW+8*s, sceneH+8*s, 5*s);

  //Interior position
  pushMatrix();

  translate(sceneX, sceneY);
  scale(sceneScale);
  translate(-interiorX, -interiorY);

  //Neutral background
  noStroke();
  fill(210, 216, 217);

  rect(interiorX, interiorY, interiorW, interiorH);

  //Cropped train interior
  imageMode(CORNER);
  noTint();

  image(trainInterior,
    interiorX, interiorY, interiorW, interiorH);

  //Passengers
  drawPassengers(level+1, 1);

  popMatrix();

  //Crowding level name
  fill(35);
  textAlign(CENTER, CENTER);
  textSize(29*s);

  text(levels[level], x+w/2, y+h-75*s);

  //Number of journeys
  textSize(45*s);

  text(crowdingCounts[level], x+w/2, y+h-30*s);

  popStyle();
}


//Feelings view
void drawFeelingView() {

  drawViewTitle("Feelings");

  float s = screenScale;

  float margin = 90*s;
  float top = 180*s;

  int cols = 4;
  int totalRows = 2;

  float cellW = (width-margin*2)/cols;
  float cellH = (height-top-60*s)/totalRows;

  for (int i = 0; i < feelingOrder.length; i++) {

    int row = i/cols;
    int col = i%cols;

    int itemsInRow = min(cols, feelingOrder.length-row*cols);

    float left = (width-itemsInRow*cellW)/2;

    float x = left+col*cellW;
    float y = top+row*cellH;

    drawFeelingIcon(feelingOrder[i], i,
      x, y, cellW, cellH);
  }
}


//Feeling icon
void drawFeelingIcon(int f, int position,
  float x, float y, float w, float h) {

  pushStyle();

  float s = screenScale;

  float diameter = min(w*0.65, h*0.68);

  float cx = x+w/2;
  float cy = y+(h-100*s)/2;

  //Character colour background
  noStroke();
  fill(characterColour);

  //Circle and square
  if (position%2 == 0) {

    circle(cx, cy, diameter);

  } else {

    rectMode(CENTER);
    rect(cx, cy, diameter, diameter, 20*s);
    rectMode(CORNER);
  }

  //Head size
  float faceW = diameter*0.83;
  float faceH = faceW*headH/headW;

  float faceX = cx-faceW/2;
  float faceY = cy-faceH/2;

  //Character head
  imageMode(CORNER);
  noTint();

  image(characterHead, faceX, faceY, faceW, faceH);

  //Facial expression
  image(faceCrops[f], faceX, faceY, faceW, faceH);

  //Feeling name
  fill(35);
  textAlign(CENTER, CENTER);
  textSize(28*s);

  text(feelingTypes[f], cx, cy+diameter/2+40*s);

  //Number of journeys
  textSize(44*s);

  text(feelingCounts[f], cx, cy+diameter/2+85*s);

  popStyle();
}


//Main title and navigation
void drawHeader() {

  fill(35);
  textAlign(CENTER, CENTER);
  textSize(24*screenScale);

  text("100 Journeys, 100 Experiences",
    width/2, 17*screenScale);

  float buttonW = width/float(modes.length);

  textSize(20*screenScale);

  for (int i = 0; i < modes.length; i++) {

    noStroke();

    if (mode == i) {
      fill(217, 203, 180);
    } else {
      fill(237, 229, 216);
    }

    rect(i*buttonW+8*screenScale,
      32*screenScale,
      buttonW-16*screenScale,
      28*screenScale, 7);

    fill(45);

    text(i + "  " + modes[i],
      i*buttonW+buttonW/2,
      46*screenScale);
  }

  //Footer
  fill(100);
  textSize(16*screenScale);

  String message =
    journeyObjects.size() + " / 100 journeys";

  if (mode == 0) {
    message += "  |  Click to enlarge";
  }

  message += "  |  ESC to close / exit";

  if (skippedRows > 0) {
    message += "  |  Skipped rows: " + skippedRows;
  }

  text(message, width/2, height-15*screenScale);
}


//Journey information
String[] getDetails(Journey j) {

  String[] details = {
    "Transport: " + transportTypes[j.transport],
    "Time period: " + timePeriods[j.period],
    "Crowding: " + levels[j.crowding-1],
    "Feeling: " + feelingTypes[j.feeling]
  };

  return details;
}


//Enlarged journey
void drawExpanded(Journey j) {

  noStroke();
  fill(0, 155);

  rect(0, 0, width, height);

  float s = screenScale;

  float w = 1200*s;
  float h = 850*s;

  float x = (width-w)/2;
  float y = (height-h)/2;

  //Panel
  fill(255, 252, 245);
  stroke(199, 187, 167);
  strokeWeight(1);

  rect(x, y, w, h, 18*s);

  //Journey ID
  fill(35);
  textAlign(CENTER, CENTER);
  textSize(35*s);

  text("Journey #" + nf(j.id, 3),
    width/2, y+45*s);

  //Vehicle size
  float zoom = 8*s;

  j.display((width-120*zoom)/2,
    y+105*s, zoom, false);

  //Journey details
  String[] details = getDetails(j);

  fill(35);
  textAlign(LEFT, CENTER);
  textSize(24*s);

  for (int i = 0; i < details.length; i++) {

    text(details[i],
      x+45*s+(i%2)*600*s,
      y+(655+(i/2)*48)*s);
  }

  //Close
  fill(100);
  textAlign(CENTER, CENTER);
  textSize(18*s);

  text("Click or press ESC to close",
    width/2, y+h-35*s);
}


//Dashboard
void drawDashboard() {

  pushMatrix();
  pushStyle();

  scale(width/1200.0, height/800.0);

  rectMode(CORNER);

  //Dashboard sections
  fill(255);
  stroke(0);
  strokeWeight(1);

  rect(40, 100, 540, 300);
  rect(620, 100, 540, 300);
  rect(40, 430, 540, 300);
  rect(620, 430, 540, 300);

  //Section titles
  fill(0);
  textAlign(CENTER, BASELINE);
  textSize(20);

  text("Transport Type", 310, 135);
  text("Time Period", 890, 135);
  text("Crowding Level", 310, 465);
  text("Feelings", 890, 465);

  //Calling Methods
  drawTransportChart();
  drawTimeChart();
  drawCrowdingChart();
  drawFeelingChart();

  popStyle();
  popMatrix();
}


//Method for drawing transport type
void drawTransportChart() {

  textAlign(LEFT, BASELINE);
  textSize(12);

  int maximum = max(1, max(transportCounts));

  for (int i = 0; i < transportTypes.length; i++) {

    float y = 150 + i*23;

    float barWidth = map(
      transportCounts[i], 0, maximum, 0, 315
    );

    //Drawing chart
    fill(0);
    text(transportTypes[i], 65, y+13);

    fill(70, 145, 200);
    stroke(0);
    rect(195, y, barWidth, 16);

    fill(0);
    text(transportCounts[i], 205+barWidth, y+13);
  }
}


//Method for drawing time period
void drawTimeChart() {

  textAlign(CENTER, BASELINE);
  textSize(13);

  int maximum = max(1, max(timeCounts));

  for (int i = 0; i < timePeriods.length; i++) {

    float x = 675 + i*120;

    float barHeight = map(
      timeCounts[i], 0, maximum, 0, 170
    );

    //Drawing chart
    fill(155, 130, 200);
    stroke(0);

    rect(x, 350-barHeight, 60, barHeight);

    fill(0);
    text(timeCounts[i], x+30, 340-barHeight);
    text(timePeriods[i], x+30, 375);
  }
}


//Method for drawing crowding level
void drawCrowdingChart() {

  textAlign(CENTER, BASELINE);
  textSize(13);

  int maximum = max(1, max(crowdingCounts));

  for (int i = 0; i < crowdingCounts.length; i++) {

    float x = 90 + i*100;

    float barHeight = map(
      crowdingCounts[i], 0, maximum, 0, 170
    );

    //Drawing chart
    fill(80, 170, 140);
    stroke(0);

    rect(x, 680-barHeight, 50, barHeight);

    fill(0);
    text(crowdingCounts[i], x+25, 670-barHeight);
    text(levels[i], x+25, 705);
  }
}


//Method for drawing feeling type
void drawFeelingChart() {

  textAlign(LEFT, BASELINE);
  textSize(13);

  int maximum = max(1, max(feelingCounts));

  for (int i = 0; i < feelingTypes.length; i++) {

    float y = 500 + i*29;

    float barWidth = map(
      feelingCounts[i], 0, maximum, 0, 260
    );

    //Drawing chart
    fill(0);
    text(feelingTypes[i], 650, y+13);

    fill(220, 130, 160);
    stroke(0);

    rect(830, y, barWidth, 17);

    fill(0);
    text(feelingCounts[i], 840+barWidth, y+13);
  }
}


//Mouse interaction
void mousePressed() {

  if (selectedJourney != null) {

    selectedJourney = null;

  } else if (mouseY >= 32*screenScale &&
             mouseY <= 60*screenScale) {

    float buttonW = width/float(modes.length);

    mode = constrain(int(mouseX/buttonW),
      0, modes.length-1);

  } else if (hoveredJourney != null &&
             mode == 0 &&
             loadMessage.length() == 0) {

    selectedJourney = hoveredJourney;
  }
}


//Keyboard interaction
void keyPressed() {

  if (key == ESC && selectedJourney != null) {

    key = 0;
    selectedJourney = null;

  } else if (key >= '0' && key <= '5') {

    mode = key-'0';
    selectedJourney = null;
  }
}
