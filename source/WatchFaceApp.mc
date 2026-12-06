// WatchFaceApp.mc — application entry point for the SimpleGlance watch face.
// Named by `entry="WatchFaceApp"` in manifest.xml. Creates the single
// WatchFaceView and forwards Garmin Connect settings changes to it.
// Drawing is in WatchFaceView.mc; see ARCHITECTURE.md for the other modules.

import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

//! Connect IQ application object for the watch face.
//! The system creates one instance at launch; it owns the only view.
class WatchFaceApp extends Application.AppBase {

    //! The face's view, kept so settings changes can be forwarded to it.
    //! Null until getInitialView() runs.
    private var _view as WatchFaceView or Null = null;

    //! Creates the application object. Called once by the system at launch.
    function initialize() {
        AppBase.initialize();
    }

    //! Lifecycle hook at app start. Intentionally empty: the face keeps no
    //! state between runs, so there is nothing to restore.
    //! @param state Launch state from the system (unused)
    function onStart(state as Dictionary?) as Void {
    }

    //! Lifecycle hook at app stop. Intentionally empty: nothing is saved.
    //! @param state Stop state from the system (unused)
    function onStop(state as Dictionary?) as Void {
    }

    //! Builds the face's only view. Called once by the system after onStart().
    //! Watch faces take no input, so no input delegate is returned.
    //! @return A one-element array holding the WatchFaceView
    function getInitialView() as [Views] or [Views, InputDelegates] {
        _view = new WatchFaceView();
        return [_view];
    }

    //! Called by the system when the user saves settings in Garmin Connect.
    //! Side effects: makes the view re-read its cached settings and asks the
    //! system to redraw, so the change shows immediately rather than at the
    //! next minute tick.
    function onSettingsChanged() as Void {
        if (_view != null) {
            (_view as WatchFaceView).onSettingsChanged();
        }
        WatchUi.requestUpdate();
    }

}
