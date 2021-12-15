//single element
class Element {

    constructor(size, xPos, yPos) {
        
        //size and position
        this.size = size;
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
    }

    //draw single element
    draw() {
        this.computeColor();
        fill(this.col);
        strokeWeight(0);

        rect(this.pos.x, this.pos.y, this.size - gap, this.size - gap);
    }

    computeColor() {
        this.hT = this.hT + random(.01);
        this.sT = this.sT + random(.01);
        this.bT = this.bT + random(.01);
        this.hue = map(noise(this.hT), 0, 1, -30, 390);
        this.sat = map(noise(this.sT), 0, 1, 35, 100);
        this.bri = map(noise(this.bT), 0, 1, 35, 100);
        this.col = color(this.hue, this.sat, this.bri);
    }
}