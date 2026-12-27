// Mineward touch controls, reusable geometry and directional policy.
// SPDX-License-Identifier: LGPL-2.1-or-later
#pragma once

#include <algorithm>
#include <cmath>

namespace mineward_touch
{
enum class Scheme { Legacy, Dpad, Joystick, Crosshair };

struct Point { int x, y; };
struct Rect {
	int x, y, w, h;
	bool contains(Point p) const {
		return p.x >= x && p.x < x + w && p.y >= y && p.y < y + h;
	}
};

inline int buttonSize(int w, int h, float density, float hud_scale, float button_scale)
{
	// Leave room for the center hotbar and the top row even on a short screen.
	const float cap = std::min(h * 0.106f, w * 0.054f);
	const float base = std::min(cap, density * 54.0f * std::max(0.8f, hud_scale));
	return std::max(1, static_cast<int>(std::lround(std::min(cap, base * button_scale))));
}

inline Point movementCenter(int h, int size)
{
	return {size * 2, h - static_cast<int>(std::lround(size * 2.8f))};
}

inline Rect dpadRect(int h, int size)
{
	auto c = movementCenter(h, size);
	return {c.x - size * 3 / 2, c.y - size * 3 / 2, size * 3, size * 3};
}

// 0 forward; directions 1..7 rotate clockwise in 45-degree steps.
// -1 is a centered/released pad. Dragging beyond the pad preserves movement.
inline int dpadSector(Point delta, int size)
{
	if (std::abs(delta.x) < size * 0.40f && std::abs(delta.y) < size * 0.40f)
		return -1;
	constexpr double pi = 3.14159265358979323846;
	int n = static_cast<int>(std::lround(std::atan2(delta.x, -delta.y) / (pi / 4)));
	return (n + 8) % 8;
}

inline float sectorAngle(int sector)
{
	constexpr float pi = 3.14159265358979323846f;
	// Luanti's mod-compatible direction-key reconstruction expects [-pi, pi].
	if (sector < 0)
		return 0.0f;
	return (sector > 4 ? sector - 8 : sector) * pi / 4.0f;
}
} // namespace mineward_touch
