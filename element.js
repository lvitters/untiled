//single element
class Element {

    constructor(size, xPos, yPos) {
        
        //size and position
        this.size = size;
        this.scale = 1;
        this.scaleT = 0;
        this.xPos = xPos;
        this.yPos = yPos;
        this.pos = createVector(this.xPos, this.yPos);
        
        //color
        this.col;
        this.hue;
        this.sat;
        this.bri;
        this.hT = random(100); //hue
        this.sT = random(100); //saturation
        this.bT = random(100); //brightness

        //shape morphing
        this.circle = [];
        this.square = [];
        this.morph = [];
        this.state = 0;

        this.initShapes();
    }

    //draw single element
    draw() {
        this.compute();
        fill(this.col);
        noStroke();
        push();
            translate(this.pos.x, this.pos.y);
            scale(this.scale);
            this.drawShapes();
        pop();
    }

    compute() {
        //color
        this.hT += random(.01);
        this.sT += random(.01);
        this.bT += random(.01);
        this.hue = map(noise(this.hT), 0, 1, -30, 390);
        this.sat = map(noise(this.sT), 0, 1, 35, 100);
        this.bri = map(noise(this.bT), 0, 1, 35, 100);
        this.col = color(this.hue, this.sat, this.bri);

        //scale
        this.scaleT += random(.01);
        this.scale = map(noise(this.scaleT), 0, 1, 0.2, 2);
    }

    initShapes() {
        // Create a circle using vectors pointing from center
        for (let angle = 0; angle < 360; angle += 9) {
            // Note we are not starting from 0 in order to match the
            // path of a circle.
            let v = p5.Vector.fromAngle(radians(angle - 135));
            v.mult(this.size/2);
            this.circle.push(v);
            // Let's fill out morph ArrayList with blank PVectors while we are at it
            this.morph.push(createVector());
        }

        // A square is a bunch of vertices along straight lines
        // Top of square
        for (let x = -this.size/2; x < this.size/2; x += this.size/2/5) {
            this.square.push(createVector(x, -this.size/2));
        }
        // Right side
        for (let y = -this.size/2; y < this.size/2; y += this.size/2/5) {
            this.square.push(createVector(this.size/2, y));
        }
        // Bottom
        for (let x = this.size/2; x > -this.size/2; x -= this.size/2/5) {
            this.square.push(createVector(x, this.size/2));
        }
        // Left side
        for (let y = this.size/2; y > -this.size/2; y -= this.size/2/5) {
            this.square.push(createVector(-this.size/2, y));
        }
    }

    drawShapes() {
        // Look at each vertex
        for (let i = 0; i < this.circle.length; i++) {
            let v1;
            // Are we lerping to the circle or square?
            if (this.state == 0) {
                v1 = this.circle[i];
            } else if (this.state == 1) {
                v1 = this.square[i];
            }
            // Get the vertex we will draw
            let v2 = this.morph[i];
            // Lerp to the target
            v2.lerp(v1, 0.05);
        }

        // Draw a polygon that makes up all the vertices
        beginShape();
            this.morph.forEach(v => {
                vertex(v.x, v.y);
            });
        endShape(CLOSE);
    }
}