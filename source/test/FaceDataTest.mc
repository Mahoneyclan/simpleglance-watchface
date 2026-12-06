// FaceDataTest.mc — unit tests for FaceData.fieldValue (bottom-row field reading).
// Compiled only into test builds (`monkeyc --unit-test`); the (:test)
// annotation keeps these functions out of the shipped watch face.
// Each test builds its own ActivityMonitor.Info (test files may only hold
// (:test) functions, so there is no shared helper) so results don't depend on the
// simulator's activity data. Heart rate and elevation read live sensor history
// and are not covered here.
// Run with: monkeydo <test.prg> fenix6 -t

import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Test;

//! Each activity field is read from the totals and formatted with its unit.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function fieldValueFormatsEachField(logger as Logger) as Boolean {
    var info = new ActivityMonitor.Info();
    info.steps = 8240;
    info.calories = 1840;
    info.distance = 530000;
    info.floorsClimbed = 12;
    var active = new ActivityMonitor.ActiveMinutes();
    active.total = 45;
    info.activeMinutesDay = active;
    Test.assertEqual(FaceData.fieldValue(FIELD_STEPS, info), "8.2k stp");
    Test.assertEqual(FaceData.fieldValue(FIELD_CALORIES, info), "1840 cal");
    Test.assertEqual(FaceData.fieldValue(FIELD_DISTANCE, info), "5.3 km");
    Test.assertEqual(FaceData.fieldValue(FIELD_FLOORS, info), "12 fl");
    Test.assertEqual(FaceData.fieldValue(FIELD_ACTIVE_MIN, info), "45 min");
    return true;
}

//! Missing totals, missing individual values and unknown fields show "--".
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function fieldValueShowsDashesWhenMissing(logger as Logger) as Boolean {
    Test.assertEqual(FaceData.fieldValue(FIELD_STEPS, null), "--");
    var empty = new ActivityMonitor.Info();
    empty.steps = null;
    empty.calories = null;
    empty.distance = null;
    empty.floorsClimbed = null;
    empty.activeMinutesDay = null;
    Test.assertEqual(FaceData.fieldValue(FIELD_STEPS, empty), "--");
    Test.assertEqual(FaceData.fieldValue(FIELD_CALORIES, empty), "--");
    Test.assertEqual(FaceData.fieldValue(FIELD_DISTANCE, empty), "--");
    Test.assertEqual(FaceData.fieldValue(FIELD_FLOORS, empty), "--");
    Test.assertEqual(FaceData.fieldValue(FIELD_ACTIVE_MIN, empty), "--");
    // FIELD_NONE and the retired value 6 are never read from the totals.
    empty.steps = 8240;
    Test.assertEqual(FaceData.fieldValue(FIELD_NONE, empty), "--");
    Test.assertEqual(FaceData.fieldValue(6, empty), "--");
    return true;
}
