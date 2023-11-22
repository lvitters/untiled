//individual tile
class Tile {

	//position
	int index;
	PVector pos;

	//size & scale
	float thisSize;
	float scale = 1;
	float scaleT = 0;

	//rotation
	float rotation = 0;
	float roT = 0;
	boolean isRotating = false;
	boolean rotatingRight;
	
	//color
	float fillCol;
	float strokeCol;
	float hue;
	float sat;
	float bri;
	float hT = 0;
	float sT = 0;

	//shape morphing
	ArrayList<PVector> circle;
	ArrayList<PVector> square;
	ArrayList<PVector> morph;
	int state = 1;

    Tile(float size, float xPos, float yPos, int index) {
        
		thisSize = size;
		pos = new PVector(xPos, yPos);
		index = index;

		circle = new ArrayList<PVector>();
		square = new ArrayList<PVector>();
		morph = new ArrayList<PVector>();

		initShapes();
    }

    //draw single tile
    void draw() {
        //do calculations
        compute();

        //set fill and stroke
        fill(fillCol);
        strokeWeight(strokeW);
        stroke(strokeCol);

        //draw shape
        push();
            translate(pos.x, pos.y);
            scale(scale);
            rotate(rotation);
            drawShape();
        pop();
    }

    void compute() {
        //color
        hT += Math.random() * (.005 - .0005) + .0005; //use JS native random function for performance
        sT += Math.random() * (.005 - .0005) + .0005; //use JS native random function for performance
        hue = map(noise(hT), 0, 1, -60, 160);
        sat = map(noise(sT), 0, 1, 10, 100);

        //apply
        fillCol = color(hue, sat, fillBrightness, fillAlpha);
        strokeCol = color(hue, sat, strokeBrightness, strokeAlpha);

        //scale
        scaleT += Math.random() * .005; //use JS native random function for performance
        scale = map(noise(scaleT), 0, 1, 0.2, 2.5);

        //rotation
        roT += Math.random() * .008; //use JS native random function for performance
        if (isRotating) rotation = map(noise(roT), 0, 1, 0, 10);
        else if (areRotating && rotatingRight) rotation = globalRotation;
        else if (areRotating && !rotatingRight) rotation = -globalRotation;
        else rotation = 0;
    }

    //initialize the (two) possible shapes with vertices
    void initShapes() {
        //create a circle using vectors pointing from center
        for (int angle = 0; angle < 360; angle += 9) {
            //note we are not starting from 0 in order to match the
            //path of a circle.
            PVector v = new PVector();
			v = PVector.fromAngle(radians(angle - 135));
            v = v.mult(thisSize/2);
			circle.add(v);
            //let's fill out morph ArrayList with blank PVectors while we are at it
            morph.add(new PVector());
        }

        //a square is a bunch of vertices along straight lines
        //top of square
        for (float x = -thisSize/2; x < thisSize/2; x += thisSize/2/5) {
            square.add(new PVector(x, -thisSize/2));
        }
        //right side
        for (float y = -thisSize/2; y < thisSize/2; y += thisSize/2/5) {
            square.add(new PVector(thisSize/2, y));
        }
        //bottom
        for (float x = thisSize/2; x > -thisSize/2; x -= thisSize/2/5) {
            square.add(new PVector(x, thisSize/2));
        }
        //left side
        for (float y = thisSize/2; y > -thisSize/2; y -= thisSize/2/5) {
            square.add(new PVector(-thisSize/2, y));
        }
    }

    void drawShape() {
        //look at each vertex
        for (int i = 0; i < circle.size(); i++) {
            PVector v1 = new PVector();
            //are we lerping to the circle or the square?
            if (state == 0) {
                v1 = circle.get(i);
            } else if (state == 1) {
                v1 = square.get(i);
            }
            //get the vertex we will draw
            PVector v2 = morph.get(i);
            //lerp to the target
            v2.lerp(v1, 0.05);
        }

        //draw a polygon that makes up all the vertices
        beginShape();
			for (PVector v : morph) {
				vertex(v.x, v.y);
			}
            //morph.forEach(v => { vertex(v.x, v.y); });
        endShape(CLOSE);
    }
}