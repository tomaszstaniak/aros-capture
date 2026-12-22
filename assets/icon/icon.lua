-- AROS Capture icon in the manner of the Gorilla set: drawn from geometry only.
-- Params: outdir. Writes AROSCapture.png and AROSCapture-selected.png.
local outdir = app.params.outdir
local pc = app.pixelColor
local N, K = 64, 8
local sqrt, abs, max, min, floor = math.sqrt, math.abs, math.max, math.min, math.floor
local LINE = 1.7                              -- outer contour, px
local BLACK, WHITE = {0, 0, 0}, {255, 255, 255}

local function box(u, v, u0, v0, u1, v1, r)   -- signed distance, rounded box
  local qx = abs(u - (u0 + u1) / 2) - (u1 - u0) / 2 + r
  local qy = abs(v - (v0 + v1) / 2) - (v1 - v0) / 2 + r
  local ax, ay = max(qx, 0), max(qy, 0)
  return sqrt(ax*ax + ay*ay) + min(max(qx, qy), 0) - r
end
local function seg(x, y, x0, y0, x1, y1, r)   -- signed distance, thick line
  local dx, dy = x1 - x0, y1 - y0
  local t = max(0, min(1, ((x-x0)*dx + (y-y0)*dy) / (dx*dx + dy*dy)))
  return sqrt((x-x0-dx*t)^2 + (y-y0-dy*t)^2) - r
end
local function near(f, x, y)                   -- f as a distance in pixels
  local d, e = f(x, y), 0.05
  if d <= 0 or d > 8 then return d end
  local gx, gy = (f(x+e, y) - f(x-e, y)) / (2*e), (f(x, y+e) - f(x, y-e)) / (2*e)
  return d / max(0.3, sqrt(gx*gx + gy*gy))
end
local function mix(a, b, t)
  t = max(0, min(1, t))
  return { a[1]+(b[1]-a[1])*t, a[2]+(b[2]-a[2])*t, a[3]+(b[3]-a[3])*t }
end

local NAME = "AROSCapture"

-- Screen space of the monitor: u to the right and slightly down, v down.
local CX, CY = 29, 24.8
local UX, UY, VX, VY = 0.985, 0.15, -0.10, 0.99
local DET = UX * VY - UY * VX
local function toFront(x, y)
  local dx, dy = x - CX, y - CY
  return (dx * VY - dy * VX) / DET, (dy * UX - dx * UY) / DET
end
local function front(u, v) return box(u, v, -23.5, -16.8, 23.5, 17, 3) end
local function side(x, y)                     -- thickness, to the right and up
  local d = 99
  for t = 0, 5 do local u, v = toFront(x - t, y + t * 0.35); d = min(d, front(u, v)) end
  return d
end
local function ellipse(x, y, cx, cy, rx, ry)
  local k = sqrt(((x-cx)/rx)^2 + ((y-cy)/ry)^2)
  return (k - 1) * min(rx, ry)
end
local function base(x, y) return min(ellipse(x, y, 29, 53.5, 17, 5.2), ellipse(x, y, 29, 56, 17, 5.2)) end
local function neck(x, y) return box(x, y, 23, 38, 35, 53, 1) end

local SX0, SY0, SX1, SY1 = -19.5, -13, 19.5, 12.5         -- picture area
local MX0, MY0, MX1, MY1 = -12.5, -8.3, 12.5, 8             -- selection frame
local function marks(u, v)                                -- its four corners
  local a, b = min(u - MX0, MX1 - u), min(v - MY0, MY1 - v)
  return min(box(a, b, -1.1, -1.1, 6, 1.1, 0.4), box(a, b, -1.1, -1.1, 1.1, 5.4, 0.4))
end

local function monitorColour(x, y)
  local u, v = toFront(x, y)
  local f = front(u, v)
  if f <= 0 then
    local p = box(u, v, SX0, SY0, SX1, SY1, 1)
    if p <= 0 then
      if p > -1 then return {14, 20, 36} end
      local m = marks(u, v)
      if m <= 0 then return WHITE end
      if m <= 0.9 then return {12, 32, 84} end
      local inside = u > MX0 and u < MX1 and v > MY0 and v < MY1
      local c = mix({84, 142, 220}, {24, 62, 140}, (v - SY0) / 27)
      if inside then c = mix({156, 204, 252}, {72, 132, 216}, (v - MY0) / 17) end
      if v < 3 - (u + 20) * 0.28 then c = mix(c, WHITE, 0.16) end       -- gloss
      return c
    end
    if box(u, v, -19, 13.9, -15.6, 15.5, 0.6) <= 0 then return {112, 214, 50} end
    if f > -1.1 and (v < -13 or u < -20) then return WHITE end           -- lit rim
    return mix({250, 250, 251}, {176, 181, 190}, (u + 23) / 47 * 0.45 + (v + 18) / 35 * 0.6)
  end
  local s = side(x, y)
  if s <= 0 then
    if f <= 0.8 then return {30, 32, 38} end
    return mix({150, 155, 166}, {84, 90, 102}, (v + 18) / 35)
  end
  if near(side, x, y) <= LINE then return BLACK end
  local n, b = neck(x, y), base(x, y)
  if n <= 0 then return mix({150, 155, 165}, {66, 71, 82}, (x - 22) / 13) end
  if n <= 1.1 and y < 54 then return BLACK end
  if b <= 0 then
    local top = ellipse(x, y, 29, 53.5, 17, 5.2)
    if top <= 0 then return mix({250, 250, 251}, {176, 181, 190}, (x - 12) / 34) end
    if top <= 0.6 then return {92, 98, 110} end
    return mix({160, 165, 175}, {96, 102, 114}, (x - 12) / 34)
  end
  if min(near(base, x, y), n) <= LINE then return BLACK end
end

local BX, BY, BR = 51.5, 50.5, 11.3           -- badge, radius with contour
local function badgeColour(x, y)
  local dx, dy = x - BX, y - BY
  local d = sqrt(dx*dx + dy*dy)
  if d > BR then return nil end
  if d > BR - LINE then return BLACK end
  local lens = sqrt(dx*dx + (dy - 0.8)^2)
  if lens <= 1.5 then return WHITE end
  local cam = min(box(dx, dy, -6, -3, 6, 4.8, 1.1), box(dx, dy, -2.7, -5, 2.7, 0, 0.8))
  if cam <= 0 and lens > 2.8 then return WHITE end
  if cam > 0 and d > BR - LINE - 0.9 then return {255, 214, 150} end
  return mix({255, 168, 62}, {214, 88, 10}, (dy + 9) / 18)
end
local function colour(x, y) return badgeColour(x, y) or monitorColour(x, y) end

-- Render with K x K samples per pixel, premultiplied.
local art = {}
for y = 0, N - 1 do for x = 0, N - 1 do
  local r, g, b, a = 0, 0, 0, 0
  for j = 0, K - 1 do for i = 0, K - 1 do
    local c = colour(x + (i + 0.5) / K, y + (j + 0.5) / K)
    if c then r = r + c[1]; g = g + c[2]; b = b + c[3]; a = a + 1 end
  end end
  local q = K * K
  art[y*N+x] = { r/q, g/q, b/q, a/q }
end end

-- Soft shadow to the lower right; the selected state is the same at 70 %.
local out, sel = Image(N, N, ColorMode.RGB), Image(N, N, ColorMode.RGB)
local function al(x, y) return (x >= 0 and y >= 0 and x < N and y < N) and art[y*N+x][4] or 0 end
for y = 0, N - 1 do for x = 0, N - 1 do
  local s, k = 0, {1, 2, 1}
  for j = -1, 1 do for i = -1, 1 do s = s + al(x-1+i, y-1+j) * k[i+2] * k[j+2] / 16 end end
  local c = art[y*N+x]
  local a = c[4] + 0.3 * s * (1 - c[4])
  if a > 0.01 then
    local function ch(v, f) return min(255, floor(v / a * f + 0.5)) end
    local A = floor(a * 255 + 0.5)
    out:drawPixel(x, y, pc.rgba(ch(c[1],1), ch(c[2],1), ch(c[3],1), A))
    sel:drawPixel(x, y, pc.rgba(ch(c[1],.7), ch(c[2],.7), ch(c[3],.7), A))
  end
end end
out:saveAs(outdir .. "/" .. NAME .. ".png")
sel:saveAs(outdir .. "/" .. NAME .. "-selected.png")
