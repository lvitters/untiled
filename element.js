//single element
function Element(s, xPos, yPos) {
    this.s = s;
    this.xPos = xPos;
    this.yPos = yPos;
    let size = this.s;

    let pos = createVector(this.xPos, this.yPos);
    let c = color(245, 100, 100, 100);

    //console.log(size + " " + this.xPos + " " + this.yPos);

    //draw single element
    this.draw = function() {
        //fill(c);
        strokeWeight(3);

        rect(pos.x, pos.y, size - gap, size - gap);
    }
}