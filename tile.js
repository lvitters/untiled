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

		//inc blobbing noise
		this.xT += map(noise(this.yT), 0, 1, 0, .1);
		this.yT += .001;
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
        //create exactly 40 vertices to match circle
        for (let i = 0; i < 40; i++) {
            let progress = i / 40; // 0 to 1 around the perimeter
            let x, y;
            
            if (progress < 0.25) {
                // top side
                let t = progress * 4;
                x = lerp(-this.size/2, this.size/2, t);
                y = -this.size/2;
            } else if (progress < 0.5) {
                // right side
                let t = (progress - 0.25) * 4;
                x = this.size/2;
                y = lerp(-this.size/2, this.size/2, t);
            } else if (progress < 0.75) {
                // bottom side
                let t = (progress - 0.5) * 4;
                x = lerp(this.size/2, -this.size/2, t);
                y = this.size/2;
            } else {
                // left side
                let t = (progress - 0.75) * 4;
                x = -this.size/2;
                y = lerp(this.size/2, -this.size/2, t);
            }
            
            this.rect.push(createVector(x, y));
        }

		// console.log(this.rect.length + " " + this.circle.length);
    }

    drawShape() {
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
				let offsetRadius = map(noise(this.xT + i * 0.1), 0, 1, -this.size * 0.005, this.size * 0.005);
				let x = offsetRadius * cos(i);
				let y = offsetRadius * sin(i);
				v2.x += x;
				v2.y += y;
			}
            //lerp to the target
            v2.lerp(v1, 0.05);
        }

		//draw a polygon that makes up all the vertices
		beginShape();
			this.morph.forEach(v => {
				vertex(v.x, v.y);
			});
		endShape(CLOSE);
		
		//debug: draw red circles at each vertex
		// push();
		// fill(255, 100, 100);
		// noStroke();
		// this.morph.forEach(v => {
		// 	circle(v.x, v.y, 3);
		// });
		// pop();
    }
}