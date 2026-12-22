int x, y, adcValue, y0 = 0;
const float ratio = 4;  /*the ratio by which the 3:1 voltage divider 
                          reduces the battery voltage */
 
const float Vref = 5;   //standard arduino voltage at ADC pins
bool lowBatteryCheck = false;
float batteryVoltage;
const float lowVoltage = 10; //for demonstration

void setup()
{
    pinMode(A0, INPUT); //takes the potentiometer reading
    pinMode(6, OUTPUT); //provides the modulated voltage to MOSFET gate
    pinMode(A1, INPUT); //adc pin reading
    Serial.begin(9600); //baud rate at 9600
}

void loop()
{
    adcValue = analogRead(A1);
    batteryVoltage = (adcValue * Vref/1023.0)*ratio;

    if (batteryVoltage < lowVoltage)
    {
        lowBatteryCheck = true;
    }

    if (lowBatteryCheck)
    {
        analogWrite(6,0);
        Serial.print("Battery: ");
        Serial.print(batteryVoltage);
        Serial.println("V - LOW BATTERY! MOTOR DISABLED!");
        delay(500);
        return;
    }

    x = analogRead(A0); //between 0-1023
    y = map(x, 0, 1023, 0, 255); //to bring dutycycle between 0-255
    while (y0 != y)
    {
        if (y0 < y)
        {
            for (int i = y0; i <= y; i++)
            {
                analogWrite(6, i); 
                delay(2);// a delay of 2 milliseconds
            }
            y0 = y;
        }
        if (y0 > y)
        {
            for (int i = y0; i >= y; i--)
            {
                analogWrite(6, i); 
                delay(2);// a delay of 2 milliseconds
            }
            y0 = y;
        }
    }
    //loop ensures soft start, soft stop and smooth variation in speed
    //printing the necessary parameters to Serial Terminal
    Serial.print("Battery: ");
    Serial.print(batteryVoltage);
    Serial.print("V, ");

    Serial.print("Input Potentiometer reading: ");
    Serial.print(x);

    Serial.print(", PWM: ");
    Serial.print(y0);

    Serial.print(", Duty Cycle: ");
    Serial.print((y0*100)/255);
    Serial.println("%");
    delay(500);
}