import net.minetest.minetest.MenuGeometry;
public final class MenuGeometryTest {
    static void inside(MenuGeometry.Bounds r,int w,int h){
        if(r.x<0||r.y<0||r.right()>w||r.bottom()>h||r.w<=0||r.h<=0)
            throw new AssertionError("Out of viewport");
    }
    public static void main(String[] args) {
        int[][] sizes={{1600,720},{1560,720},{1440,648},{1920,1080},{800,450},{960,540},{720,360}};
        for(int[] s:sizes){
            int w=s[0],h=s[1];
            MenuGeometry.Bounds t=MenuGeometry.title(w,h);inside(t,w,h);
            if(t.w>=w*.5||t.h>=h*.18)throw new AssertionError("Title oversized");
            int bottom=t.bottom();
            for(int i=0;i<4;i++){
                MenuGeometry.Bounds b=MenuGeometry.button(w,h,i);
                inside(b,w,h);
                if(b.y<bottom)throw new AssertionError("Overlap");
                bottom=b.bottom();
            }
            inside(MenuGeometry.version(w,h),w,h);
            System.out.printf("PASS %dx%d title=%dx%d; buttons=%dx%d%n",w,h,t.w,t.h,MenuGeometry.button(w,h,0).w,MenuGeometry.button(w,h,0).h);
        }
        MenuGeometry.Bounds r=MenuGeometry.title(1600,720);
        if(r.w!=598||r.h!=89)throw new AssertionError("A02s target geometry mismatch");
    }
}
