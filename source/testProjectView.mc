import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Time.Gregorian;
import Toybox.Weather;
import Toybox.Complications;

class testProjectView extends WatchUi.WatchFace {

    hidden var canBurnIn as Boolean = false;

    function initialize() {
        WatchFace.initialize();

        if(System.getDeviceSettings() has :requiresBurnInProtection) { canBurnIn = System.getDeviceSettings().requiresBurnInProtection; }
        // updateProperties();
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
        // setLayout(Rez.Layouts.WatchFace(dc));
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
    }

    // Update the view
    function onUpdate(dc as Dc) as Void {

         // Reset the background - needs to be here because screen needs to reset every second
        // if this is NOT here.. the update visuals will stack, making it unreadable.
        
    // For device that use the 10% luminance rule, use
    // System.getDisplayMode to see which render mode
    // to use.





        dc.setColor(Graphics.COLOR_WHITE,Graphics.COLOR_BLACK);
        dc.clear();

        // background?
        var backImage = WatchUi.loadResource(Rez.Drawables.BackgroundIcon);
        dc.drawBitmap(0, 0, backImage);
        
        // Get and format the current time.
        var timeFormat = "$1$:$2$";
        var clockTime = System.getClockTime();

        var today = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var hours = clockTime.hour;

        System.println(hours);
        
        if (!System.getDeviceSettings().is24Hour) {
            if (hours > 12) {
                hours = hours - 12;
            }
        } 
        
        
        // else {   
        //         timeFormat = "$1$:$2$";
        //         hours = hours.format("%02d");  
        // }

        // Today's moon age calcualtion - use for jellyfish icon
        var year = today.year;
        var month = today.month;
        var day = today.day;

        // testing different known jellyfish dates to make sure algorithm works
        // var year = 2025;
        // var month = 11;
        // var day = 16;

        var k1 = (month - 14.0)/12.0;
        var min = clockTime.min;
        //may need to make this convert to 24 hrs...
        var dayFraction = (hours/24.0) + (min/1440.0);

        var julianDate = ((1461.00*(year+4800.0+k1))/4.00)
                            + ((367.00*(month-2-12*k1))/12.00)
                            - ((3.00*((year+4900.00+k1)/100.00))/4.00)
                            + day - 32075.0;
                 
        julianDate += dayFraction;

        var moonCycle = 29.530588853;
        var refNewMoon = 2451550.1;

        var daysSinceNewMoon = julianDate - refNewMoon;
        var moonAge = daysSinceNewMoon/moonCycle;

        // get decimnal part of fraction..
        moonAge = moonAge - Math.floor(moonAge);

        // make sure it's positive...
        if (moonAge < 0 ) {
            moonAge += 1;
        }
        // get moonAge in days...?
        moonAge = moonAge*29.530588853;

        var timeString = Lang.format(timeFormat, [hours, clockTime.min.format("%02d")]);
        var weekdayArray = ["Day", "Sun", "Mon", "Tues", "Wed", "Thur", "Fri", "Sat"] as Array<String>;
        var monthArray = ["Month", "Jan", "Feb", "Mar", "Apr", "May", "June", "July", "Aug", "Sep", "Oct", "Nov", "Dec"] as Array<String>;
        
        var centerX = (dc.getWidth()) / 2;
        var centerY = (dc.getHeight()) / 2;

        var iconsFont = WatchUi.loadResource(Rez.Fonts.IconFont);
        var smallFont = WatchUi.loadResource(Rez.Fonts.SmallFont);
        var medFont = WatchUi.loadResource(Rez.Fonts.MedFont);
        var largeFont = WatchUi.loadResource(Rez.Fonts.LargeFont);

        //Activity Info - steps, ..?
        var activityInfo = ActivityMonitor.getInfo();
       
        var userSteps = activityInfo.steps;
        //for testing
        // var userSteps = 9999;
        

        // what I need to use for steps string formatting.. if over 10,000, convert to 'k' format
        if (userSteps >= 10000) {
            userSteps = userSteps/1000;
            userSteps = userSteps.format("%.1f");
            userSteps = userSteps.toString() + "k";
            
        } else {
            userSteps = userSteps.toString();
        }


        // if (activityInfo.steps != null){userSteps = activityInfo.steps.toNumber();}else{userSteps=0;}
        var timeDim = dc.getTextDimensions(timeString, largeFont);
        var timeY = timeDim[1]/2;

        // Draw and format the time
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, centerY-timeY, largeFont, timeString, Graphics.TEXT_JUSTIFY_CENTER);
        // dc.setColor(0x2AFA3F, Graphics.COLOR_TRANSPARENT);

        // Format and draw the date
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, centerY*.23, medFont, weekdayArray[today.day_of_week]+" "+ monthArray[today.month]+" "+ today.day, Graphics.TEXT_JUSTIFY_CENTER);

        // ADD THE JELLIES!!!
        // If today's moon age is between 14.25 and 15.25 days, it is a full moon. If the moon's age is between 14.25+8 and 15.25+12, then jellies should appear...
        var dateDim = dc.getTextDimensions(weekdayArray[today.day_of_week], medFont);
        var dateY = dateDim[1];
        if (moonAge >= 14+7 && moonAge < 14.5+8){
            dc.drawText(centerX*.3, centerY*.23+dateY, iconsFont, "$", Graphics.TEXT_JUSTIFY_CENTER);
        } else if (moonAge >= 14.5+8 && moonAge < 14.5+9){
            dc.drawText(centerX*.5, centerY*.23+dateY, iconsFont, "$$$", Graphics.TEXT_JUSTIFY_CENTER);
        } else if (moonAge >= 14.5+9 && moonAge < 14.5+10) {
            dc.drawText(centerX, centerY*.23+dateY, iconsFont, "$$$$", Graphics.TEXT_JUSTIFY_CENTER);
        } else if (moonAge >= 14.5+10 && moonAge < 14.5+11) {
            dc.drawText(centerX*1.5, centerY*.23+dateY, iconsFont, "$$$", Graphics.TEXT_JUSTIFY_CENTER);
        } else if (moonAge >= 14.5+11 && moonAge < 14.5+12) {
            dc.drawText(centerX*1.7, centerY*.23+dateY, iconsFont, "$", Graphics.TEXT_JUSTIFY_CENTER);
        }
        
        // Format and draw the steps
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX*.5, centerY+100, smallFont, userSteps, Graphics.TEXT_JUSTIFY_LEFT);

        //add steps icon next to step count
        var stepsDim = dc.getTextDimensions("!", iconsFont);
        // var stepsTextDim = dc.getTextDimensions(userSteps, smallFont);
        var stepsX = (centerX*.5 - 3 - stepsDim[0]/2);
        var stepsY = (centerY+100); 

        dc.setColor(0xffffff, Graphics.COLOR_TRANSPARENT);
        dc.drawText(stepsX, stepsY,  iconsFont, "!", Graphics.TEXT_JUSTIFY_CENTER); // steps icon



        // Format and draw watch battery %
        var batteryPercent = System.getSystemStats().battery;
        // var batteryPercent = 75;  // For testing...
        var batteryText = Lang.format("$1$%", [batteryPercent.format("%2d")]);
        dc.drawText(centerX, centerY*1.75, smallFont, batteryText, Graphics.TEXT_JUSTIFY_LEFT);

        // Get the battery text dimensions.. should position battery rectangle icon off of these values.
        var batteryDim = dc.getTextDimensions(batteryText, smallFont);
        var rectangleHeight = batteryDim[1]/2;
        var rectangleX = (centerX) - 40;
        var rectangleY = centerY*1.75 + batteryDim[1]*.3; 

        dc.setColor(0xffffff, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(rectangleX, rectangleY, 30, rectangleHeight, 2);

        // dimensions for small rectangle next to big one (make it look more like a battery)
        dc.setColor(0xffffff, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(rectangleX+32, rectangleY+3, 3, 10, 2);
     

        var fillX = 30;
        // batteryPercent = 36;
        // change X value based on current batter %
        if (batteryPercent >= 50) {
            // System.println("HERE");
            //set color to a nice green
            dc.setColor(0x13e04e, Graphics.COLOR_TRANSPARENT);
            //calculate the x value
            fillX = 30*(batteryPercent/100.0);
            // System.println(fillX);
            dc.fillRoundedRectangle(rectangleX, rectangleY, fillX, rectangleHeight, 2);
            
        } else if (batteryPercent < 50 && batteryPercent > 25) {
            //set color to a nice yellow
            dc.setColor(0xf0ef51, Graphics.COLOR_TRANSPARENT);
            //calculate the x value
            fillX = 30*(batteryPercent/100.0);
            // System.println(batteryPercent/100.0); // rounding down to 0... need to not do this.. deciminal to 2 places min.
        
            // System.println(fillX);
            // System.println(fillX);
            dc.fillRoundedRectangle(rectangleX, rectangleY, fillX, rectangleHeight, 2);
        } else {
            // System.println("HERE");
            //set color to a nice red
            dc.setColor(0xf01b49, Graphics.COLOR_TRANSPARENT);
            //calculate the x value
            fillX = 30*(batteryPercent/100.0);
            // System.println(fillX);
            dc.fillRoundedRectangle(rectangleX, rectangleY, fillX, rectangleHeight, 2);
            
        }

        var currentLocation = Weather.getCurrentConditions().observationLocationPosition;
        var sunriseTime = Weather.getSunrise(currentLocation, Time.now());
        var sunsetTime = Weather.getSunset(currentLocation, Time.now());

        var sunriseInfo = Gregorian.info(sunriseTime, Time.FORMAT_SHORT);
        var sunsetInfo = Gregorian.info(sunsetTime, Time.FORMAT_SHORT);

        var sunriseHour = sunriseInfo.hour;
        var sunriseMin = sunriseInfo.min;
        var sunsetHour = sunsetInfo.hour;
        var sunsetMin = sunsetInfo.min;

        // add sunrise/sunset times to watchface
        if(Time.now().compare(sunsetTime) <= 0){
            dc.setColor(0xffffff, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX*1.35, centerY+100, smallFont, sunsetHour + ":" + sunsetMin, Graphics.TEXT_JUSTIFY_LEFT);
            // var sunDim = dc.getTextDimensions("(", iconsFont);
            // var sunTimeDim = dc.getTextDimensions(sunsetHour + ":" + sunsetMin, smallFont);
            dc.drawText(centerX*1.35-3, centerY+100, iconsFont, "(", Graphics.TEXT_JUSTIFY_RIGHT);
        } else {
            dc.setColor(0xffffff, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX*1.35, centerY+100, smallFont, sunriseHour + ":" + sunriseMin, Graphics.TEXT_JUSTIFY_LEFT);
            // var sunDim = dc.getTextDimensions("&", iconsFont);
            // var sunTimeDim = dc.getTextDimensions(sunsetHour + ":" + sunsetMin, smallFont);
            dc.drawText(centerX*1.35-3, centerY+100, iconsFont, "&", Graphics.TEXT_JUSTIFY_CENTER);
        }
        
        
        System.println(currentLocation.toDegrees());
        System.println("Sunset Time: "+ sunsetHour + ":" + sunsetMin);
        System.println("Sunrise Time: " + sunriseHour + ":" + sunriseMin);
        System.println(sunsetTime);

    }

         

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }

    // The user has just looked at their watch. Timers and animations may be started here.
    function onExitSleep() as Void {
    }

    // Terminate any active timers and prepare for slow updates.
    function onEnterSleep() as Void {
    }

}
