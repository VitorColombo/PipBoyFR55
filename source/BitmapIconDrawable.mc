import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Lang;

class BitmapIconDrawable extends WatchUi.Drawable {
    var mFrames;       // Array para guardar as imagens
    var mCurrentFrame; // Qual quadro estamos mostrando (0, 1, 2 ou 3)
    var mX, mY;
    
    function initialize(params) {
        mX = params[:x];
        mY = params[:y];
        mCurrentFrame = 0;
        
        // CARREGANDO OS 4 FRAMES
        // Importante: Se der erro de memória no relógio real, reduza para 2 frames aqui.
        mFrames = [
            WatchUi.loadResource(Rez.Drawables.Vault0),
            WatchUi.loadResource(Rez.Drawables.Vault1),
            WatchUi.loadResource(Rez.Drawables.Vault2),
            WatchUi.loadResource(Rez.Drawables.Vault3)
        ];
        
        Drawable.initialize(params);
    }

    // Função que troca a imagem (Chamada pelo onUpdate)
    function nextFrame() {
        if (mFrames != null && mFrames.size() > 1) {
            mCurrentFrame = mCurrentFrame + 1;
            if (mCurrentFrame >= mFrames.size()) {
                mCurrentFrame = 0;
            }
        }
    }
    
    function draw(dc as Graphics.Dc) as Void {
        // Proteção: Se o array não carregou, não desenha
        if (mFrames == null) { return; }

        var img = mFrames[mCurrentFrame];
        if (img != null) {
            dc.drawBitmap(mX, mY, img);
        }
    }
}