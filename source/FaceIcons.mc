// FaceIcons.mc — the small heart and bell icons drawn on the side panels.
// Used by WatchFaceView's panel drawing. Drawn by hand from circles and
// rectangles rather than from an icon font, which avoids loading a second
// font resource (and the licensing of third-party icon fonts).

import Toybox.Graphics;
import Toybox.Lang;

//! Hand-drawn panel icons. Each is ~16 px tall and centred on a panel's top
//! border line, so the line appears to pass behind it.
//! Side effects: drawing only; leaves the dc colour set to the last colour used.
module FaceIcons {

    //! Draws a small heart with a 1 px background-coloured outline. The lobes
    //! overlap the hour digits, so without the outline the heart merges into
    //! digits of the same colour.
    //! @param dc Drawing context for the screen
    //! @param cx Horizontal centre of the icon in pixels
    //! @param cy The border line's y position in pixels
    //! @param fgColor Icon colour
    //! @param bgColor Background colour, used for the outline
    function drawHeart(dc as Dc, cx as Number, cy as Number, fgColor as Number, bgColor as Number) as Void {
        // The outline is the same shape stamped at the 8 surrounding 1 px offsets.
        dc.setColor(bgColor, Graphics.COLOR_TRANSPARENT);
        for (var dx = -1; dx <= 1; dx++) {
            for (var dy = -1; dy <= 1; dy++) {
                if (dx != 0 || dy != 0) { fillHeart(dc, cx + dx, cy + dy); }
            }
        }
        dc.setColor(fgColor, Graphics.COLOR_TRANSPARENT);
        fillHeart(dc, cx, cy);
    }

    //! Fills the heart shape in the dc's current colour. Two lobes sit above
    //! cy, the V-point below it.
    //! @param dc Drawing context for the screen
    //! @param cx Horizontal centre of the icon in pixels
    //! @param cy The border line's y position in pixels
    function fillHeart(dc as Dc, cx as Number, cy as Number) as Void {
        dc.fillCircle(cx - 3, cy - 4, 3);          // left lobe
        dc.fillCircle(cx + 3, cy - 4, 3);          // right lobe
        dc.fillRectangle(cx - 5, cy - 2, 11, 2);   // bridge (connects lobes)
        dc.fillRectangle(cx - 4, cy,      9, 2);
        dc.fillRectangle(cx - 3, cy + 2,  7, 2);
        dc.fillRectangle(cx - 2, cy + 4,  5, 2);
        dc.fillRectangle(cx - 1, cy + 6,  3, 1);
        dc.fillCircle(cx, cy + 7, 1);               // tip
    }

    //! Draws a small bell. The dome is a circle whose lower half is erased
    //! with the background colour, then the body, rim and clapper are drawn.
    //! @param dc Drawing context for the screen
    //! @param cx Horizontal centre of the icon in pixels
    //! @param cy The border line's y position in pixels
    //! @param fgColor Icon colour
    //! @param bgColor Background colour, used to cut the dome
    function drawBell(dc as Dc, cx as Number, cy as Number, fgColor as Number, bgColor as Number) as Void {
        dc.setColor(fgColor, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy - 2, 5);
        dc.setColor(bgColor, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - 6, cy - 2, 12, 6);
        dc.setColor(fgColor, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx - 5, cy - 2, 10, 5);
        dc.fillRectangle(cx - 6, cy + 3, 12, 2);
        dc.fillCircle(cx, cy + 7, 2);
    }

}
