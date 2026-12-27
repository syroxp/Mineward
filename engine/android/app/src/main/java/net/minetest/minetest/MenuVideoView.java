package net.minetest.minetest;

import android.app.ActivityManager;
import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Shader;
import android.graphics.SurfaceTexture;
import android.media.MediaCodecInfo;
import android.media.MediaCodecList;
import android.media.MediaPlayer;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.view.Surface;
import android.view.TextureView;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.ImageButton;
import android.widget.ImageView;
import java.io.File;
import java.util.Locale;

/** Hardware-decoded, silent, looping Home backdrop. The actual game menu actions
 * are routed back to the native main-menu script; this view never loads a world. */
public final class MenuVideoView extends FrameLayout implements TextureView.SurfaceTextureListener {
    public interface ActionListener { void selected(int action); }
    private final File pack;
    private final TextureView video;
    private final ImageView poster, title, version;
    private final View scrim;
    private final ImageButton[] buttons = new ImageButton[4];
    private final Handler handler = new Handler(Looper.getMainLooper());
    private final ActionListener actions;
    private final boolean spanish;
    private final Runnable watchdog = this::checkReady;
    private MediaPlayer player;
    private Surface surface;
    private int quality = 0, videoWidth = 0, videoHeight = 0;
    private boolean running = true, prepared = false, rendered = false, closed = false;
    private long frameWindowStart;
    private int frames, slowWindows;
    
    public MenuVideoView(Context context, File packDir, boolean isSpanish, ActionListener listener) {
        super(context);
        pack = packDir;
        spanish = isSpanish;
        actions = listener;
        setBackgroundColor(0xff111014);
        setClickable(true);
        poster = image("mineward_lobby.png", ImageView.ScaleType.CENTER_CROP);
        addView(poster, match());
        video = new TextureView(context);
        video.setSurfaceTextureListener(this);
        video.setAlpha(0f);
        addView(video, match());
        scrim = new View(context) {
            private final Paint shade = new Paint();
            @Override protected void onDraw(Canvas c) {
                shade.setShader(new LinearGradient(0,0,getWidth()*.55f,0,
                    new int[]{0x88000000,0x41000000,0x00000000},new float[]{0,.55f,1},Shader.TileMode.CLAMP));
                c.drawRect(0,0,getWidth(),getHeight(),shade);
            }
        };
        scrim.setVisibility(INVISIBLE);
        addView(scrim, match());
        title = image("mw_wordmark.png",ImageView.ScaleType.FIT_XY);
        addView(title,new LayoutParams(1,1));
        String lang=spanish?"es":"en";
        String[] asset={"play","settings","market","quit"};
        String[] labels=spanish?new String[]{"Jugar","Ajustes","Contenido","Salir"}:
                new String[]{"Play","Settings","Marketplace","Save & Quit"};
        for(int i=0;i<buttons.length;i++){
            final int action=i+1;
            ImageButton b=new ImageButton(context);
            b.setBackgroundColor(0x00000000);
            b.setPadding(0,0,0,0);
            b.setScaleType(ImageView.ScaleType.FIT_XY);
            b.setImageBitmap(bitmap("mw_"+asset[i]+"_"+lang+".png"));
            b.setContentDescription(labels[i]);
            b.setFocusable(true);
            b.setFocusableInTouchMode(false);
            b.setOnClickListener(v->actions.selected(action));
            buttons[i]=b;
            addView(b,new LayoutParams(1,1));
        }
        version=image("mw_version.png",ImageView.ScaleType.FIT_XY);
        addView(version,new LayoutParams(1,1));
    }

    private Bitmap bitmap(String name) {
        BitmapFactory.Options options = new BitmapFactory.Options();
        options.inScaled=false;
        return BitmapFactory.decodeFile(new File(pack,name).getAbsolutePath(),options);
    }

    private ImageView image(String file, ImageView.ScaleType mode) {
        ImageView view=new ImageView(getContext());
        view.setScaleType(mode);
        view.setImageBitmap(bitmap(file));
        view.setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_NO);
        return view;
    }
    private static LayoutParams match(){return new LayoutParams(LayoutParams.MATCH_PARENT,LayoutParams.MATCH_PARENT);}
    private static void measureExact(View view,MenuGeometry.Bounds r){
        view.measure(MeasureSpec.makeMeasureSpec(r.w,MeasureSpec.EXACTLY),
                MeasureSpec.makeMeasureSpec(r.h,MeasureSpec.EXACTLY));
    }
    private static void layoutExact(View view,MenuGeometry.Bounds r){
        view.layout(r.x,r.y,r.right(),r.bottom());
    }

    // FrameLayout measured previously added MATCH_PARENT images before onSizeChanged.
    // Measure with final child bounds first, then lay out those exact bounds. No
    // setLayoutParams/requestLayout during layout, including subsequent resizes.
    @Override protected void onMeasure(int widthSpec,int heightSpec) {
        final int w=Math.max(1,MeasureSpec.getSize(widthSpec));
        final int h=Math.max(1,MeasureSpec.getSize(heightSpec));
        setMeasuredDimension(w,h);
        final MenuGeometry.Bounds full=MenuGeometry.full(w,h);
        measureExact(poster,full);
        measureExact(video,full);
        measureExact(scrim,full);
        measureExact(title,MenuGeometry.title(w,h));
        for(int i=0;i<buttons.length;i++)
            measureExact(buttons[i],MenuGeometry.button(w,h,i));
        measureExact(version,MenuGeometry.version(w,h));
    }

    @Override protected void onLayout(boolean changed,int left,int top,int right,int bottom) {
        final int w=right-left,h=bottom-top;
        if(w<=0||h<=0)return;
        final MenuGeometry.Bounds full=MenuGeometry.full(w,h);
        layoutExact(poster,full);
        layoutExact(video,full);
        layoutExact(scrim,full);
        layoutExact(title,MenuGeometry.title(w,h));
        for(int i=0;i<buttons.length;i++)
            layoutExact(buttons[i],MenuGeometry.button(w,h,i));
        layoutExact(version,MenuGeometry.version(w,h));
        adjustVideo();
        if(quality==0&&surface!=null)startDecoder(preferredQuality(w,h));
    }

    private int preferredQuality(int w,int h){
        ActivityManager manager=(ActivityManager)getContext().getSystemService(Context.ACTIVITY_SERVICE);
        ActivityManager.MemoryInfo info=new ActivityManager.MemoryInfo();
        if(manager!=null)manager.getMemoryInfo(info);
        final long mem=info.totalMem;
        final int shortSide=Math.min(w,h);
        // The owner's Galaxy A02s (SM-A025 family) always requests 720p first.
        if(Build.MODEL.toUpperCase(Locale.ROOT).startsWith("SM-A025"))return 720;
        if(shortSide>=1000&&mem>=3500L*1024*1024&&supportsHardware(1920,1080))return 1080;
        if(shortSide<600||mem>0&&mem<1400L*1024*1024)return 480;
        return 720;
    }

    private boolean supportsHardware(int w,int h){
        try{
            for(MediaCodecInfo codec:new MediaCodecList(MediaCodecList.REGULAR_CODECS).getCodecInfos()){
                if(codec.isEncoder())continue;
                String name=codec.getName().toLowerCase(Locale.ROOT);
                if(Build.VERSION.SDK_INT>=29&&!codec.isHardwareAccelerated())continue;
                if(name.startsWith("omx.google.")||name.startsWith("c2.android."))continue;
                for(String type:codec.getSupportedTypes())if(type.equalsIgnoreCase("video/avc")){
                    if(codec.getCapabilitiesForType(type).getVideoCapabilities().areSizeAndRateSupported(w,h,24))return true;
                }
            }
        }catch(RuntimeException ignored){}
        return false;
    }

    private void startDecoder(int requested){
        if(closed||surface==null||!running)return;
        releasePlayer();
        quality=requested;
        File file=new File(pack,"mineward_menu_"+quality+".mp4");
        if(!file.isFile()){fallback();return;}
        try{
            final MediaPlayer p=new MediaPlayer();
            player=p;
            p.setDataSource(file.getAbsolutePath());
            p.setSurface(surface);
            p.setVolume(0f,0f);
            p.setLooping(true);
            p.setOnPreparedListener(mp->{
                if(player!=mp||closed)return;
                prepared=true;
                videoWidth=mp.getVideoWidth();videoHeight=mp.getVideoHeight();
                adjustVideo();
                if(running)mp.start();
            });
            p.setOnVideoSizeChangedListener((mp,w,h)->{
                if(player!=mp)return;
                videoWidth=w;videoHeight=h;adjustVideo();
            });
            p.setOnInfoListener((mp,what,extra)->{
                if(player==mp&&what==MediaPlayer.MEDIA_INFO_VIDEO_RENDERING_START)showVideo();
                return false;
            });
            p.setOnErrorListener((mp,what,extra)->{
                if(player==mp)handler.post(()->{if(player==mp)fallback();});
                return true;
            });
            p.prepareAsync();
            handler.postDelayed(watchdog,4500);
        }catch(Exception ex){fallback();}
    }

    private void showVideo(){
        if(closed||!running||!prepared)return;
        rendered=true;
        video.setAlpha(1f);
        scrim.setVisibility(VISIBLE);
        handler.removeCallbacks(watchdog);
    }

    private void adjustVideo(){
        if(videoWidth<=0||videoHeight<=0||video.getWidth()==0||video.getHeight()==0)return;
        float w=video.getWidth(),h=video.getHeight();
        float scale=Math.max(w/videoWidth,h/videoHeight);
        Matrix m=new Matrix();
        m.setScale(videoWidth*scale/w,videoHeight*scale/h,w*.5f,h*.5f);
        video.setTransform(m);
    }

    private void checkReady(){if(running&&!rendered&&!closed)fallback();}
    private void fallback(){
        if(closed||!running)return;
        if(quality>720){startDecoder(720);return;}
        if(quality>480){startDecoder(480);return;}
        releasePlayer();
        quality=480;
    }
    private void releasePlayer(){
        handler.removeCallbacks(watchdog);
        rendered=false;prepared=false;frames=0;slowWindows=0;frameWindowStart=0;
        video.setAlpha(0f);scrim.setVisibility(INVISIBLE);
        MediaPlayer p=player;player=null;
        if(p!=null){try{p.release();}catch(RuntimeException ignored){}}
    }

    public void pausePlayback(){
        running=false;
        handler.removeCallbacks(watchdog);
        if(player!=null&&prepared)try{player.pause();}catch(IllegalStateException ignored){}
    }
    public void resumePlayback(){
        if(closed)return;
        running=true;frames=0;frameWindowStart=0;slowWindows=0;
        if(player!=null&&prepared){
            try{player.start();if(!rendered)handler.postDelayed(watchdog,4500);}
            catch(IllegalStateException e){fallback();}
        }else if(surface!=null)startDecoder(quality>0?quality:preferredQuality(getWidth(),getHeight()));
    }
    public void close(){
        if(closed)return;
        closed=true;running=false;releasePlayer();
        handler.removeCallbacksAndMessages(null);
        if(surface!=null){surface.release();surface=null;}
    }

    @Override public void onSurfaceTextureAvailable(SurfaceTexture texture,int w,int h){
        if(closed)return;
        surface=new Surface(texture);
        startDecoder(preferredQuality(w,h));
    }
    @Override public void onSurfaceTextureSizeChanged(SurfaceTexture texture,int w,int h){adjustVideo();}
    @Override public boolean onSurfaceTextureDestroyed(SurfaceTexture texture){
        releasePlayer();
        if(surface!=null){surface.release();surface=null;}
        quality=0;
        return true;
    }
    @Override public void onSurfaceTextureUpdated(SurfaceTexture texture){
        if(!prepared||closed||!running)return;
        showVideo();
        long now=android.os.SystemClock.uptimeMillis();
        if(frameWindowStart==0)frameWindowStart=now;
        frames++;
        if(now-frameWindowStart>=4000){
            float rate=1000f*frames/(now-frameWindowStart);
            slowWindows=rate<13f?slowWindows+1:0;
            frames=0;frameWindowStart=now;
            if(slowWindows>=2&&quality>480)handler.post(this::fallback);
        }
    }
}
