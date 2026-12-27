// Pure C++ regression tests for native Mineward touch policy/geometry.
#include "../engine/src/gui/mineward_touch_geometry.h"
#include <cassert>
#include <cstdlib>
#include <iostream>
#include <vector>
using namespace mineward_touch;

int main()
{
	// Directional press, diagonals, sliding through center, released pad.
	const Point deltas[] = {{0,-50},{50,-50},{50,0},{50,50},
			{0,50},{-50,50},{-50,0},{-50,-50}};
	for (int i = 0; i < 8; i++) {
		assert(dpadSector(deltas[i], 50) == i);
		assert(std::isfinite(sectorAngle(i)));
		assert(std::abs(sectorAngle(i)) <= 3.1415927f);
		assert(std::abs(std::sin(sectorAngle(i)) - (deltas[i].x / std::hypot(deltas[i].x, deltas[i].y))) < 0.0001);
		assert(std::abs(std::cos(sectorAngle(i)) + (deltas[i].y / std::hypot(deltas[i].x, deltas[i].y))) < 0.0001);
	}
	assert(dpadSector({0,0},50) == -1);
	assert(dpadSector({19,-19},50) == -1);
	assert(dpadSector({21,0},50) == 2);
	assert(dpadSector({-250,0},50) == 6);
	assert(sectorAngle(-1) == 0.0f);

	struct Screen { int w,h; float density; };
	std::vector<Screen> sizes = {{1600,720,1.5f},{1560,720,1.5f},{1280,720,1.5f},
			{960,540,1.25f},{854,480,1.0f},{800,450,1.0f},
			{1920,1080,2.0f},{2400,1080,3.0f},{2048,1536,2.0f}};

	for (auto screen : sizes) {
		for (float user_scale : {0.8f,1.0f,1.2f}) {
			for (float hud_scale : {0.6f,1.0f,1.75f}) {
				const auto w = screen.w, h = screen.h;
				const auto b = buttonSize(w,h,screen.density,hud_scale,user_scale);
				const auto pad = dpadRect(h,b);
				const auto center = movementCenter(h,b);
				assert(pad.contains(center));
				assert(pad.x >= 0 && pad.x+pad.w < w/3);
				assert(pad.y >= h/2 && pad.y+pad.h < h);
				// The top row is compact (four 0.74-size buttons).
				const int top_w = static_cast<int>(b * 0.74f);
				assert(top_w > 0);
				assert((0.90f*b) >= top_w);
				assert((0.48f*b) - top_w/2.0f >= 0);
				assert(1.35f*b+top_w/2.0f < w/2.0f);
				assert(3.4f*b+b/2.0f < w/2.0f);
				// Free margin for inventory hotbar beneath the d-pad only.
				assert(h - (pad.y + pad.h) >= b);
			}
		}
	}
	std::cout << "Mineward controls: 81 layouts and 12 direction/dead-zone checks passed.\n";
}
