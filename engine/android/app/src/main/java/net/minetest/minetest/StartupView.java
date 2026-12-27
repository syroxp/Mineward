package net.minetest.minetest;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Rect;
import android.graphics.RectF;
import android.os.SystemClock;
import android.view.View;

/** Mineward's loading screen; the logo is art, the progress bar is drawn live. */
public final class StartupView extends View {
    private final Bitmap logo;
    private final Rect logoSource;
    private final RectF bounds = new RectF();
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);
    private float displayed = 0f;
    private float target = 0f;
    private long lastFrame = 0L;
    private boolean indeterminate = true;

    public StartupView(Context context) {
        super(context);
        logo = BitmapFactory.decodeResource(getResources(), R.drawable.aegis_community_logo);
        logoSource = new Rect(24, 340, 1000, 688);
        setContentDescription("Aegis Community — Loading");
        setClickable(true);
        setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_YES);
    }

    public void setInitialProgress(int progress) {
        displayed = target = Math.max(0f, Math.min(1f, progress / 100f));
        indeterminate = false;
        invalidate();
    }

    public void setProgress(int progress) {
        indeterminate = progress < 0;
        if (!indeterminate) {
            target = Math.max(target, Math.min(1f, progress / 100f));
        }
        invalidate();
    }

    @Override
    protected void onDraw(Canvas canvas) {
        super.onDraw(canvas);
        canvas.drawColor(0xff080808);
        float w = getWidth(), h = getHeight();
        if (w <= 0 || h <= 0) return;
        float designWidth = Math.min(w, h * 16f / 9f);
        float logoW = designWidth * .36f;
        float logoH = logoW * logoSource.height() / logoSource.width();
        bounds.set((w-logoW)/2, h*.46f-logoH/2, (w+logoW)/2, h*.46f+logoH/2);
        paint.setColor(0xffffffff);
        canvas.drawBitmap(logo, logoSource, bounds, paint);

        long now = SystemClock.uptimeMillis();
        float dt = lastFrame == 0 ? .016f : Math.min(.05f, (now-lastFrame)/1000f);
        lastFrame = now;
        float barW = designWidth * .50f;
        float barH = Math.max(3f, h * .018f);
        float left = (w-barW)/2, top = h*.76f-barH/2;
        paint.setColor(0xff222222);
        canvas.drawRect(left, top, left+barW, top+barH, paint);

        if (indeterminate) {
            float phase = (now % 1500L) / 1500f;
            float start = phase * 1.28f - .28f;
            paint.setColor(0xfff5f5f5);
            canvas.drawRect(left+Math.max(0,start)*barW, top,
                    left+Math.min(1,start+.28f)*barW, top+barH, paint);
        } else {
            displayed = Math.min(target, displayed + dt * 2.8f);
            paint.setColor(0xfff5f5f5);
            canvas.drawRect(left, top, left+displayed*barW, top+barH, paint);
        }
        if (indeterminate || displayed < target)
            postInvalidateOnAnimation();
    }
}
