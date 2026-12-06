// FaceData.mc — reads the values shown on the face from the watch.
// Used by WatchFaceView. Each function reads one source (activity totals,
// sensor history, live workout data), handles missing values, and returns
// display text via FaceFormat. Kept apart from drawing so the view only
// lays out and draws.

import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.SensorHistory;

//! Watch data readers for the face. Every function returns "--" rather than
//! failing when the watch has no value (sensor off, no history yet, unsupported model).
//! Side effects: none beyond reading the watch's data APIs.
module FaceData {

    //! How many one-minute heart-rate history samples to check, newest first,
    //! before showing "--". 5 minutes keeps the value recent.
    const HR_LOOKBACK = 5;

    //! Reads one bottom-row field from the watch and formats it.
    //! @param field One of the FIELD_* constants
    //! @param actInfo Today's activity totals, or null if unavailable
    //! @return The formatted value, or "--" when the data is missing
    function fieldValue(field as Number, actInfo as ActivityMonitor.Info or Null) as String {
        if (field == FIELD_ELEVATION) {
            if (!(Toybox has :SensorHistory) || !(SensorHistory has :getElevationHistory)) { return "--"; }
            var sample = SensorHistory.getElevationHistory({:order => SensorHistory.ORDER_NEWEST_FIRST}).next();
            var metres = (sample != null) ? sample.data : null;
            return (metres != null) ? FaceFormat.elevationText(metres) : "--";
        }
        if (actInfo == null) { return "--"; }
        if (field == FIELD_STEPS) {
            var steps = actInfo.steps;
            return (steps != null) ? FaceFormat.stepsText(steps) : "--";
        }
        if (field == FIELD_CALORIES) {
            var cal = actInfo.calories;
            return (cal != null) ? FaceFormat.countText(cal, "cal") : "--";
        }
        if (field == FIELD_DISTANCE) {
            var cm = actInfo.distance;
            return (cm != null) ? FaceFormat.distanceText(cm) : "--";
        }
        if (field == FIELD_FLOORS) {
            var floors = actInfo.floorsClimbed;
            return (floors != null) ? FaceFormat.countText(floors, "fl") : "--";
        }
        if (field == FIELD_ACTIVE_MIN) {
            var active = actInfo.activeMinutesDay;
            return (active != null) ? FaceFormat.countText(active.total, "min") : "--";
        }
        return "--";
    }

    //! Reads the heart rate: the live workout reading if one is running,
    //! otherwise the newest valid one-minute sample from the last HR_LOOKBACK
    //! minutes of the watch's history.
    //! @return Beats per minute as text, or "--" when neither is available
    function heartRateText() as String {
        var actInfo = Activity.getActivityInfo();
        var live = (actInfo != null) ? actInfo.currentHeartRate : null;
        if (live != null) {
            return live.toString();
        }
        if (ActivityMonitor has :getHeartRateHistory) {
            // Look back over the newest few one-minute samples so one gap
            // (e.g. the watch briefly off the wrist) doesn't blank the panel.
            var history = ActivityMonitor.getHeartRateHistory(HR_LOOKBACK, true);
            for (var i = 0; i < HR_LOOKBACK; i++) {
                var sample = history.next();
                if (sample == null) { break; }
                // heartRate can be null as well as INVALID_HR_SAMPLE; both mean "no reading".
                var bpm = sample.heartRate;
                if (bpm != null && bpm != ActivityMonitor.INVALID_HR_SAMPLE) {
                    return bpm.toString();
                }
            }
        }
        return "--";
    }

}
