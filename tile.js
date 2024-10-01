//individual tile
class Tile {

    constructor(size, xPos, yPos, index) {
        
        //position
        this.index = index;
        this.pos = createVector(xPos, yPos);

        //size & scale
        this.size = size;
        this.scale = 1;
        this.scaleT = 0;
		this.lerpedScale = 0;

		//noise shape
		this.xT = Math.random() * 100; //use JS native random function for performance
		this.yT = Math.random() * 100; //use JS native random function for performance
		this.isBlobbing = false;

        //rotation
        this.rotation = 0;
        this.roT = 0;
        this.isRotating = false;
        
        //color
        this.fillCol;
        this.strokeCol;
        this.hue;
        this.sat;
        this.bri;
        this.hT = 0;
        this.sT = 0;

        //shape morphing
        this.circle = [];
        this.rect = [];
        this.morph = [];
        this.state = 1;

        this.initShapes();
    }

    //draw single tile
    draw() {
        //do calculations
        this.compute();

        //set fill and stroke
        fill(this.fillCol);
        strokeWeight(strokeW);
        stroke(this.strokeCol);

        //draw shape
        push();
            translate(this.pos.x, this.pos.y);
            scale(this.lerpedScale);
            rotate(this.rotation);
            this.drawShape();
        pop();
    }

    compute() {
        //color
        this.hT += Math.random() * (.005 - .0005) + .0005; //use JS native random function for performance
        this.sT += Math.random() * (.005 - .0005) + .0005; //use JS native random function for performance
        this.hue = map(noise(this.hT), 0, 1, -60, 160);
        this.sat = map(noise(this.sT), 0, 1, 10, 100);

        //apply
        this.fillCol = color(this.hue, this.sat, fillBrightness, fillAlpha);
        this.strokeCol = color(this.hue, this.sat, strokeBrightness, strokeAlpha);

        //scale
        this.scaleT += Math.random() * .005; //use JS native random function for performance
        if (!this.isBlobbing) this.scale = map(noise(this.scaleT), 0, 1, 0.3, 2.5);
		else this.scale = map(noise(this.scaleT), 0, 1, 0.7, 3);		//make blobs bigger for more overlapping
		this.lerpedScale = lerp(this.lerpedScale, this.scale, 0.05);	//lerp to scale to mask transition

        //rotation
        this.roT += Math.random() * .008; //use JS native random function for performance
        if (this.isRotating) this.rotation = map(noise(this.roT), 0, 1, 0, 10);
        else if (areRotating && this.rotatingRight) this.rotation = globalRotation;
        else if (areRotating && !this.rotatingRight) this.rotation = -globalRotation;
        else this.rotation = 0;
    }

    //initialize the (two) possible shapes with vertices
    initShapes() {
        //create a circle using vectors pointing from center
        for (let angle = 0; angle < 360; angle += 9) {
            //note we are not starting from 0 in order to match the
            //path of a circle.
            let v = p5.Vector.fromAngle(radians(angle - 135));
            v.mult(this.size/2);
            this.circle.push(v);
            //let's fill out morph ArrayList with blank PVectors while we are at it
            this.morph.push(createVector());
        }

        //a rect is a bunch of vertices along straight lines
        //top of rect
        for (let x = -this.size/2; x < this.size/2; x += this.size/2/5) {
            this.rect.push(createVector(x, -this.size/2));
        }
        //right side
        for (let y = -this.size/2; y < this.size/2; y += this.size/2/5) {
            this.rect.push(createVector(this.size/2, y));
        }
        //bottom
        for (let x = this.size/2; x > -this.size/2; x -= this.size/2/5) {
            this.rect.push(createVector(x, this.size/2));
        }
        //left side
        for (let y = this.size/2; y > -this.size/2; y -= this.size/2/5) {
            this.rect.push(createVector(-this.size/2, y));
        }
    }

    drawShape() {
		//init xT
		if (this.isBlobbing) var xT = Math.random() * 100; //use JS native random function for performance
        //look at each vertex
        for (let i = 0; i < this.circle.length; i++) {
            let v1;
            //are we lerping to the circle or the rect?
            if (this.state == 0) {
                v1 = this.circle[i];
            } else if (this.state == 1) {
                v1 = this.rect[i];
            }
            //get the vertex we will draw
            let v2 = this.morph[i];
			//apply blobbing or not
			if (this.isBlobbing) {
				let offsetRadius = map(noise(this.xT), 0, 1, -.3, .3);
				//console.log("index: " + this.index + " offset: " + offsetRadius);
				let x = offsetRadius * cos(i);
				let y = offsetRadius * sin(i);
				v2.x += x;
				v2.y += y;
				//xT += Math.random() * (.004 - .002) + .002; //use JS native random function for performance
			}
            //lerp to the target
            v2.lerp(v1, 0.05);
        }

		//inc yOffset
		//this.yT += Math.random() * (.004 - .002) + .002; //use JS native random function for performance
		this.xT += map(noise(this.yT), 0, 1, 0, .1);
		this.yT += .001;

		//draw a polygon that makes up all the vertices
		beginShape();
			this.morph.forEach(v => {
				vertex(v.x, v.y);
			});
		endShape(CLOSE);
    }
}