var elements = [];
var elementSize;
var gap;
var elementsPerRow = 10;

function setup() {
    createCanvas(windowWidth, windowHeight);
    colorMode(HSB, 360, 100, 100);
    rectMode(CENTER);

    //determine size of single element
    elementSize = (windowWidth / elementsPerRow);

    //determine size of gap
    gap = - (elementSize / 5);

    pushElements();
}

function draw() {
    background(255);
    translate(elementSize/2, elementSize/2);
    drawElements();
}

//push elements to list
function pushElements() {
    for (let i = 0; i < (windowWidth / elementSize); i++) {
        for (let j = 0; j < (windowHeight / elementSize); j++) {
            elements.push(new Element(elementSize, i * elementSize, j * elementSize));
        }
    }
}

//draw all elements in list
function drawElements() {
    for (let i = 0; i < elements.length; i++) {
        let b = elements[i];
        b.draw();
    }
}

//check key presses
function keyPressed() {
    if (key == "1") {
        for (let i = 0; i < elements.length; i++) {
            let b = elements[i];
            b.state = 0;
        }
    }    
    if (key == "2") {
        for (let i = 0; i < elements.length; i++) {
            let b = elements[i];
            b.state = 1;
        }
    }
}