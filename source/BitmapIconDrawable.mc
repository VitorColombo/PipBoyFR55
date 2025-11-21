import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Lang;

class BitmapIconDrawable extends WatchUi.Drawable {
    var mFrames;
    var mCurrentFrame; 
    var mX, mY;
    
    function initialize(params) {
        mX = params[:x];
        mY = params[:y];
        mCurrentFrame = 0;
        
        mFrames = [
            WatchUi.loadResource(Rez.Drawables.Vault0),
            WatchUi.loadResource(Rez.Drawables.Vault1),
            WatchUi.loadResource(Rez.Drawables.Vault2),
            WatchUi.loadResource(Rez.Drawables.Vault3)
        ];
        
        Drawable.initialize(params);
    }

    function nextFrame() {
        if (mFrames != null && mFrames.size() > 1) {
            mCurrentFrame = mCurrentFrame + 1;
            if (mCurrentFrame >= mFrames.size()) {
                mCurrentFrame = 0;
            }
        }
    }
    
    function draw(dc as Graphics.Dc) as Void {
        if (mFrames == null) { return; }

        var img = mFrames[mCurrentFrame];
        if (img != null) {
            dc.drawBitmap(mX, mY, img);
        }
    }
}