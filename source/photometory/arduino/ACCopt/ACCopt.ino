#include <Tone.h>
#define LI 7
#define LO 0
#define OI 8
#define OO 2
#define SI 10
#define SO 4
#define TI 12
#define TO 6
Tone tone1;

void setup() {
  // put your setup code here, to run once:
  pinMode(OI, INPUT);  // opt trg
  pinMode(TI, INPUT); // tone trg
  pinMode(SI, INPUT); // stim trg
  pinMode(OO, OUTPUT); // opt
  pinMode(LO, OUTPUT); //light
  pinMode(OO, OUTPUT); // opt
  pinMode(SO, OUTPUT); // stim
  pinMode(TO, OUTPUT); // tone
  tone1.begin(TO);
}

void loop() {
  // put your main code here, to run repeatedly:
  int Of = 0;
  int Sf = 0;
  int Tf = 0;
  int num = 0;
  int stmdelay = 100; //us
  int onoff = 0;
  int list[] = {4,8,16,32,64,128};
  int listindex[] = {3, 1, 0, 4, 2, 5, 1, 5, 3, 0, 4, 2, 0, 2,
                     1, 3, 5, 4, 0, 3, 5, 4, 1, 2, 5, 4, 0, 1,
                     3, 2, 4, 3, 0, 5, 1, 2, 1, 4, 2, 0, 3, 5, 
                     3, 2, 0, 4, 5, 1, 0, 5, 1, 2, 3, 4, 3, 1, 
                     5, 4, 0, 2, 5, 4, 3, 2, 1, 0, 3, 1, 2, 5, 
                     4, 0, 0, 1, 5, 3, 4, 2, 4, 1, 0, 5, 2, 3, 
                     1, 0, 5, 4, 2, 3};
  while(onoff == 0){
    delay(1);
    Tf = digitalRead(TI);
    Sf = digitalRead(SI);
    Of = digitalRead(OI);
    onoff = Tf + 2*Sf + 4*Of;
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
      for (int j = 0; j < 90; j++){
          for (int i = 0; i < list[listindex[j]]; i++){
             // light
             digitalWrite(OO, HIGH);
             delay(2);
             digitalWrite(OO, LOW);
             delay(3);
          }
          delay(7000);
      }
  }
}
