package net.minetest.minetest;

/** One source of truth for the home layout, independent of display density. */
public final class MenuGeometry {
    private MenuGeometry() {}
    public static final class Bounds {
        public final int x,y,w,h;
        private Bounds(float x,float y,float w,float h){
            this.x=Math.round(x);this.y=Math.round(y);
            this.w=Math.max(1,Math.round(w));this.h=Math.max(1,Math.round(h));
        }
        public int right(){return x+w;}
        public int bottom(){return y+h;}
    }
    public static Bounds full(int w,int h){return new Bounds(0,0,w,h);}
    public static Bounds title(int w,int h){
        final float width=Math.min(w*.41f,h*.83f);
        return new Bounds(w*.051f,h*.071f,width,width*7f/47f);
    }
    public static Bounds button(int w,int h,int i){
        if(i<0||i>=4)throw new IllegalArgumentException("Button index");
        final float width=Math.min(w*.40f,h*.51f);
        return new Bounds(w*.051f,h*.392f+i*h*.10f,width,width/5.25f);
    }
    public static Bounds version(int w,int h){
        final float width=h*.105f;
        return new Bounds(w-width-w*.035f,h*.90f,width,width*8f/36f);
    }
}
