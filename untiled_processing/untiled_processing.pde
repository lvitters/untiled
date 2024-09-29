import codeanticode.syphon.*; // import the library
SyphonServer server; // create a syphon server object

//grid
ArrayList<Tile> tiles;
float tileSize;
float gap;
float tilesPerRow = 17;

//switch between modes / shapes
boolean areOverlapping = true;
boolean areMorphing = false;
float morphCounter = 0;
float morphTime = 180;
int mode = 1;
float nextModeSwitch = 10; //init with 10 seconds
float modeSwitchCounter = 0;
float nextShapeSwitch = 10; //init with 10 seconds
float shapeSwitchCounter = 0;
float maxSwitchTime = 30; //in seconds

//global stroke thickness
float strokeW; //strokeWeight
float strT = 0;   //strokeWeight noise value

//global rotation
float globalRotation = 0;
int rotationMode = 1;
boolean areRotating = false;
boolean areRotatingRandomDirections = false;

//lerping
float lerpCount;
float lerpTime = 480;   //in frames

//background color lerping
float bgColor = 360;
float bgColorTarget;

//fill color alpha lerping
float fillAlpha = 0;
float fillAlphaTarget;

//fill color brightness lerping
float fillBrightness = 0;
float fillBrightnessTarget;

//stroke color brightness lerping
float strokeBrightness = 0;
float strokeBrightnessTarget;

//stroke color alpha lerping
float strokeAlpha = 100;
float strokeAlphaTarget;

//debug
boolean debug = false;

void settings() {
    size(1360, 1040, P2D);       //limit for performance
    PJOGL.profile=1;
}

void setup() {
    colorMode(HSB, 100, 100, 100, 100);
    rectMode(CENTER);
    frameRate(60);
    pixelDensity(1);    //limit for performance
    
    // Create syhpon server to send frames out to other client(s)
    server = new SyphonServer(this, "Processing Syphon");

    buildGrid();
    pushTiles();
    randomMode();
    randomRotationMode();
}

void draw() {
    background(bgColor);

	  keyPressed();

    timedEvents();

    incMorphCounter();

    //translate tiles to middle of their position in grid
    translate(tileSize/2, tileSize/2);

    computeLerping();

    drawTiles();
    
    server.sendScreen(); // now send all that to client(s)

    if (debug) showDebug();  
}

//push tiles to list
void pushTiles() {
	tiles = new ArrayList<Tile>();
    for (float i = -1; i < (width / tileSize) + 1; i++) {
        for (float j = -1; j < (height / tileSize) + 1; j++) {
            tiles.add(new Tile(tileSize, i * tileSize, (j * tileSize), tiles.size()));
        }
    }
    //shuffle once at beginning in order to not get fish scale effect
    java.util.Collections.shuffle(tiles);
}

//draw all tiles in list
void drawTiles() {
    
    //reset bool
    areOverlapping = false;

    //change strokeWeight globally with noise
    strT += Math.random() * (.005 - .0005) + .0005; //use JS native random function for performance
    strokeW = map(noise(this.strT), 0, 1, -10, tileSize * (2/3)); //map from -10 so that it will "stick" to 1 sometimes
    if (strokeW <= 2) strokeW = 2;

    //increment globalRotation
    globalRotation += .02;

    //display tiles and check for scale
    for (int i = 0; i < tiles.size(); i++) {
        Tile b = tiles.get(i);
        b.draw();
        
        //are any tiles overlapping? (if the scale is over 1 and it is not only circles then they not overlapping); only set areOverlapping to true if it is false for performance
        if (((b.scale >= 1) || (b.state == 1)) && areOverlapping == false) areOverlapping = true;
    }
}

//determine grid
void buildGrid() {
    //determine size of single tiles
    tileSize = (width / tilesPerRow);

    //determine size of gap
    gap = - (tileSize / 5);
}

//switch the shapes in time interval
void switchShapes() {
    areMorphing = true;
    if (tiles.get(0).state == 1) println("circles");
    else println("squares");
    for (int i = 0; i < tiles.size(); i++) {
        Tile b = tiles.get(i);
        b.state++;
        if (b.state > 1) {
            b.state = 0;
        }
    }
}

//increment counter to check if shapes are morphing or not (for rotationMode switching)
void incMorphCounter() {
    //increment counter and reset after 3 seconds (180 frames)
    morphCounter++;
    if (morphCounter > morphTime) {
        morphCounter = 0;
        areMorphing = false;
    }
}

//change between modes and rotation modes after X seconds if some conditions are met
void timedEvents() {
    modeSwitchCounter++;
    shapeSwitchCounter++;

    //modes
    if (modeSwitchCounter % (nextModeSwitch * 60) == 0) {
        randomMode();
        nextModeSwitch = floor(random(10, maxSwitchTime));
        modeSwitchCounter = 0;

        //console.log("next mode switch: + nextModeSwitch")
    }

    //shapes
    if (shapeSwitchCounter % (nextShapeSwitch * 60) == 0) {
        switchShapes();
        if (tiles.get(0).state == 1) {
			nextShapeSwitch = floor(random(10, maxSwitchTime));
		} 
        else {
			nextShapeSwitch = floor(random(10, maxSwitchTime/2));     //circles should be there for less time than squares
		}
        shapeSwitchCounter = 0;

        //console.log("next shape switch: " + nextShapeSwitch);
    }

    //rotation modes
    //if only circles are there, every x seconds, if the shapes aren't currently morphing, switch between rotation modes
    //(to hide the transition between rotation and no rotation)
    if (tiles.get(0).state == 0 && (frameCount % 300 == 0) && areMorphing == false) {
        randomRotationMode();
    }

    //once every second, if no tiles are overlapping, shuffle the tiles so they will overlap differently 
    //(because they are drawn on top of each other in the order of the array index)
    if ((frameCount % 60 == 0) && (!areOverlapping)) {
        java.util.Collections.shuffle(tiles);
    }

    //reset noise values for all tiles, only when there is no color (to mask the change), try this every 30 seconds
    if ((strokeBrightnessTarget == 0) && (fillBrightnessTarget == 0) && (frameCount % (60 * 30) == 0)) resetNoise();
}

//lerp value to target over time
float lerpOverTime(float value, float target) {
    //console.log(lerpCount);
    if (value != target && lerpCount < lerpTime) {
        lerpCount++;
        float amt = lerpCount/lerpTime;
        float lerped = lerp(value, target, amt);
        value = floor(lerped);

        //keep lerp from "hanging" at the last digits
        if (target > value) value += 1;
        else if (target < value) value -= 1;
    } else {
        lerpCount = 0;
        value = target;
    }
    return value;
}

//lerp color values to their targets
void computeLerping() {
    //console.log("bgColorTarget: " + bgColorTarget + "\n" + "fillAlphaTarget: " + fillAlphaTarget + "\n" +  "fillBrightnessTarget: " + fillBrightnessTarget + "\n" +  "strokeAlphaTarget: " + strokeAlphaTarget + "\n" +  "strokeBrightnessTarget: " + strokeBrightnessTarget);

    bgColor = lerpOverTime(bgColor, bgColorTarget);
    fillAlpha = lerpOverTime(fillAlpha, fillAlphaTarget);
    fillBrightness = lerpOverTime(fillBrightness, fillBrightnessTarget);
    strokeAlpha = lerpOverTime(strokeAlpha, strokeAlphaTarget);
    strokeBrightness = lerpOverTime(strokeBrightness, strokeBrightnessTarget);
}

//assign values depending on mode
void applyMode() {
    switch (mode) {
        case 1:
            bgColorTarget = 360;
            fillAlphaTarget = 0;
            fillBrightnessTarget = 0;
            strokeAlphaTarget = 100;
            strokeBrightnessTarget = 0;
        break;
        case 2:
            bgColorTarget = 360;
            fillAlphaTarget = 0;
            fillBrightnessTarget = 0;
            strokeAlphaTarget = 50;
            strokeBrightnessTarget = 0;
        break;
        case 3:
            bgColorTarget = 360;
            fillAlphaTarget = 50;
            fillBrightnessTarget = 0;
            strokeAlphaTarget = 0;
            strokeBrightnessTarget = 0;
        break;
        case 4:
            bgColorTarget = 360;
            fillAlphaTarget = 50;
            fillBrightnessTarget = 100;
            strokeAlphaTarget = 0;
            strokeBrightnessTarget = 0;
        break;
        case 5:
            bgColorTarget = 0;
            fillAlphaTarget = 0;
            fillBrightnessTarget = 0;
            strokeAlphaTarget = 100;
            strokeBrightnessTarget = 100;
        break;
        case 6:
            bgColorTarget = 0;
            fillAlphaTarget = 100;
            fillBrightnessTarget = 100;
            strokeAlphaTarget = 100;
            strokeBrightnessTarget = 0;
        break;
        case 7:
            bgColorTarget = 0;
            fillAlphaTarget = 100;
            fillBrightnessTarget = 100;
            strokeAlphaTarget = 0;
            strokeBrightnessTarget = 100;
        break;
        case 8:
            bgColorTarget = 0;
            fillAlphaTarget = 50;
            fillBrightnessTarget = 100;
            strokeAlphaTarget = 0;
            strokeBrightnessTarget = 100;
        break;
        case 9:
            bgColorTarget = 0;
            fillAlphaTarget = 0;
            fillBrightnessTarget = 100;
            strokeAlphaTarget = 50;
            strokeBrightnessTarget = 100;
        break;
        case 10:
            bgColorTarget = 0;
            fillAlphaTarget = 50;
            fillBrightnessTarget = 100;
            strokeAlphaTarget = 100;
            strokeBrightnessTarget = 0;
        break;
    }     
}

//go to next mode
void nextMode() {
    if (mode < 10) mode += 1;
    else mode = 1;
    println("mode: " + mode);

    applyMode();
}

//go to random mode
void randomMode() {
    mode = floor(random(1, 11));
    println("mode: " + mode);

    applyMode();
}

//switch between no rotation, global rotation and individual rotation
void applyRotationMode() {
    switch (rotationMode) {
        case 1:
            areRotating = false;
            for (int i = 0; i < tiles.size(); i++) {
                Tile b =  tiles.get(i);
                b.isRotating = false;
            }
            break;
        case 2:
            areRotating = false;
            for (int i = 0; i < tiles.size(); i++) {
                Tile b =  tiles.get(i);
                b.isRotating = true;
            }
            break;
        case 3:
            areRotating = true;
            for (int i = 0; i < tiles.size(); i++) {
                Tile b =  tiles.get(i);
                b.isRotating = false;
                b.rotatingRight = true;
            }
            break;
        case 4:
            areRotating = true;
            for (int i = 0; i < tiles.size(); i++) {
                Tile b =  tiles.get(i);
                b.isRotating = false;
                b.rotatingRight = false;
            }
            break;
        case 5:
            areRotating = true;
            for (int i = 0; i < tiles.size(); i++) {
                Tile b =  tiles.get(i);
                b.isRotating = false;
                if (random(2) < 1) b.rotatingRight = false;
                else b.rotatingRight = true;
            }
            break;
    }
}

//go to next rotation mode and apply
void nextRotationMode() {
    if (rotationMode < 5) rotationMode += 1;
    else rotationMode = 1;
    println("rotationMode: " + rotationMode);
    applyRotationMode();
}

//go to random rotation mode and apply
void randomRotationMode() {
    rotationMode = floor(random(1, 6));
    println("rotationMode: " + rotationMode);
    applyRotationMode();
}

//check key presses
void keyPressed() {
	if (keyPressed) {
		//circles
		if (key == '1') {
			for (int i = 0; i < tiles.size(); i++) {
				Tile b =  tiles.get(i);
				b.state = 0;
			}
		}

		//squares    
		if (key == '2') {
			for (int i = 0; i < tiles.size(); i++) {
				Tile b =  tiles.get(i);
				b.state = 1;
			}
		}

		//cycle through modes (q key)
		if (keyCode == 81) {
			nextMode();
		}

		//random mode (w key)
		if (keyCode == 87) {
			randomMode();
		}

		//cycle through rotation modes (e key)
		if (keyCode == 69) {
			nextRotationMode();
		}

		//random rotation mode (r key)
		if (keyCode == 82) {
			randomRotationMode();
		}

		//reset noise (n key)
		if (keyCode == 78) {
			resetNoise();
		}

		//order array by ascending index (a key)
		if (keyCode == 65) {
			//orderArrayByAscendingIndex(tiles);
		}

		//shuffle array randomly (s key)
		if (keyCode == 83) {
			java.util.Collections.shuffle(tiles);
		}

		//draw FPS (f key)
		if (keyCode == 70) {
			debug = !debug;
		}
	}
}

//render how many FPS the sketch is running at
void showDebug() {
    fill(255);
    noStroke();
    rect(30, 5, 60, 30);

    fill(0, 100, 100);
    textSize(20);
    text("fps: " + floor(frameRate), 0, 10);
}

//reset noise time value for all tiles
void resetNoise() {
    println("noise reset");
    
    for(int i = 0; i < tiles.size(); i++) {
        Tile b =  tiles.get(i);
        b.hT = 0;
        b.sT = 0;
    }
}

/*
//order array by index in ascending order (unused)
void orderArrayByAscendingIndex(ArrayList<Tile> array) {
    println("array ordered by ascending index");
    
    ArrayList<Tile> temp;

    for (let i = 0; i < array.length; i++) {
        let b = array.get(i);
        temp.set(b.index) = b;
    }

    for (let i = 0; i < temp.length; i++) {
        array.set(i) = temp.set(i);
    }
}
*/
