#include <Tone.h>
#define LI 7
#define LO 0
#define OI 8
#define OO 2
#define SI 10
#define SO 4
#define TI 12
#define TO 6
#define TO2 3

Tone tone1;
Tone tone2;

void setup() {
  // put your setup code here, to run once:
  pinMode(LO, OUTPUT); //light
  pinMode(OO, OUTPUT); // opt
  pinMode(SO, OUTPUT); // stim
  pinMode(TO, OUTPUT); // tone
  pinMode(TO2, OUTPUT); // tone
  tone1.begin(TO);
  tone2.begin(TO2);
  pinMode(LI, INPUT);  // light trg    
  pinMode(OI, INPUT);  // opt trg
  pinMode(SI, INPUT); // stim trg
  pinMode(TI, INPUT); // tone trg
}
void loop() {
  // put your main code here, to run repeatedly:
  int onoff = 0;
  int Tf = 0;
  int Sf = 0;
  int Of = 0;
  int Lf = 0;
  int stmdelay = 100; //us
  int optdelay = 300; //ms
  while(onoff == 0){
    delay(10);
    onoff = 0;
    Tf = digitalRead(TI);
    Sf = digitalRead(SI);
    Of = digitalRead(OI);
    Lf = digitalRead(LI);
    onoff = Tf + 2*Sf + 4*Of + 8*Lf;
  }
   if (onoff == 1){
       tone1.play(12000,150);
       delay(200);
   } else if (onoff == 2){
       digitalWrite(SO, HIGH);
       delayMicroseconds(stmdelay);
       digitalWrite(SO, LOW);
       delay(200);
   } else if (onoff == 3){
       tone1.play(12000,150);
       digitalWrite(SO, HIGH);
       delayMicroseconds(stmdelay);
       digitalWrite(SO, LOW);
       delay(200);
   } else if (onoff == 4){
       for (int i = 0; i < 64; i++){
        // light
         digitalWrite(OO, HIGH);
         delay(2);
         digitalWrite(OO, LOW);
         delay(3);
       }
   } else if (onoff == 5){
       tone1.play(12000,150);
       delay(optdelay);
       for (int i = 0; i < 4; i++){
          // light
         digitalWrite(OO, HIGH);
         delay(2);
         digitalWrite(OO, LOW);
         delay(3);
       }
   } else if (onoff == 7){
       tone1.play(12000,150);
       digitalWrite(SO, HIGH);
       delayMicroseconds(stmdelay);
       digitalWrite(SO, LOW);
       /*
       delay(optdelay);
       for (int i = 0; i < 8; i++){
        // light
         digitalWrite(OO, HIGH);
         delay(2);
         digitalWrite(OO, LOW);
         delay(3);
       }
       */
   } else if (onoff == 8){
       for (int i = 0; i < 4; i++){
        // light
         digitalWrite(LO, HIGH);
         delay(50);
         digitalWrite(LO, LOW);
         delay(50);
       }
   } else if (onoff == 9){
       tone1.play(12000,150);
       delay(optdelay);
       for (int i = 0; i < 8; i++){
          // light
         digitalWrite(OO, HIGH);
         delay(2);
         digitalWrite(OO, LOW);
         delay(3);
       }
   } else {
       delay(100);
   } 
}
