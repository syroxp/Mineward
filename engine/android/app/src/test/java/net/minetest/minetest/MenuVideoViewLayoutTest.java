package net.minetest.minetest;

import android.app.Activity;
import android.view.View;
import android.view.WindowManager;
import android.widget.ImageButton;
import java.io.File;
import java.util.concurrent.atomic.AtomicInteger;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.robolectric.Robolectric;
import org.robolectric.RobolectricTestRunner;
import org.robolectric.annotation.Config;
import static org.junit.Assert.*;

/** Regression for the real A02s screenshot: children previously measured at
 * MATCH_PARENT while onSizeChanged replaced layout params too late. */
@RunWith(RobolectricTestRunner.class)
@Config(sdk=32, manifest=Config.NONE)
public final class MenuVideoViewLayoutTest {
    private void bounds(View view,MenuGeometry.Bounds r){
        assertEquals(r.w,view.getMeasuredWidth());
        assertEquals(r.h,view.getMeasuredHeight());
        assertEquals(r.x,view.getLeft());
        assertEquals(r.y,view.getTop());
        assertEquals(r.right(),view.getRight());
        assertEquals(r.bottom(),view.getBottom());
    }

    @Test public void exactInitialAndResizedBoundsAndRealClickListeners() {
        Activity activity=Robolectric.buildActivity(Activity.class).setup().get();
        File pack=new File("../../textures/base/pack").getAbsoluteFile();
        assertTrue("Bundled title asset missing",new File(pack,"mw_wordmark.png").isFile());
        AtomicInteger action=new AtomicInteger();
        MenuVideoView menu=new MenuVideoView(activity,pack,false,action::set);
        int[][] screens={{1600,720},{1440,648},{1560,720},{1920,1080},{800,450}};
        for(int[] screen:screens){
            int w=screen[0],h=screen[1];
            menu.measure(View.MeasureSpec.makeMeasureSpec(w,View.MeasureSpec.EXACTLY),
                    View.MeasureSpec.makeMeasureSpec(h,View.MeasureSpec.EXACTLY));
            menu.layout(0,0,w,h);
            assertEquals(9,menu.getChildCount());
            for(int i=0;i<3;i++)bounds(menu.getChildAt(i),MenuGeometry.full(w,h));
            bounds(menu.getChildAt(3),MenuGeometry.title(w,h));
            for(int i=0;i<4;i++){
                assertTrue(menu.getChildAt(i+4) instanceof ImageButton);
                bounds(menu.getChildAt(i+4),MenuGeometry.button(w,h,i));
                assertTrue(menu.getChildAt(i+4).performClick());
                assertEquals(i+1,action.get());
            }
            bounds(menu.getChildAt(8),MenuGeometry.version(w,h));
        }
        menu.close();
        activity.finish();
    }

    @Test public void immersiveModeRequestsBothBarsHidden() {
        Activity activity=Robolectric.buildActivity(Activity.class).setup().get();
        ImmersiveMode.apply(activity);
        final int visibility=activity.getWindow().getDecorView().getSystemUiVisibility();
        final int required=View.SYSTEM_UI_FLAG_FULLSCREEN |
                View.SYSTEM_UI_FLAG_HIDE_NAVIGATION |
                View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY;
        assertEquals(required,visibility & required);
        assertTrue((activity.getWindow().getAttributes().flags &
                WindowManager.LayoutParams.FLAG_FULLSCREEN)!=0);
        assertEquals(0,activity.getWindow().getAttributes().flags &
                WindowManager.LayoutParams.FLAG_FORCE_NOT_FULLSCREEN);
        activity.finish();
    }
}
