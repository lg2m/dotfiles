// Cursor trail: a short tapered smear from the previous to the current
// cursor position, fading out over DURATION seconds.
//
// Ghostty (>= 1.2) uniforms: iCurrentCursor / iPreviousCursor are
// vec4(x, y, width, height) in pixels with (x, y) the top-left corner in
// GL coordinates (origin bottom-left); iTimeCursorChange is when it moved;
// iCurrentCursorColor follows the terminal theme.

const float DURATION = 0.2;
const float MAX_ALPHA = 0.65;

vec2 center(vec4 r) {
  return vec2(r.x + r.z * 0.5, r.y - r.w * 0.5);
}

// Distance to segment a-b, plus how far along it (0 = a, 1 = b).
vec2 segment(vec2 p, vec2 a, vec2 b) {
  vec2 pa = p - a;
  vec2 ba = b - a;
  float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0);
  return vec2(length(pa - ba * h), h);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  fragColor = texture(iChannel0, fragCoord / iResolution.xy);

  float t = (iTime - iTimeCursorChange) / DURATION;
  if (t >= 1.0) {
    return;
  }

  vec2 head = center(iCurrentCursor);
  vec2 start = center(iPreviousCursor);
  if (distance(head, start) < 2.0) {
    return;
  }

  // The tail chases the head with an ease-out, so the smear shrinks.
  float ease = 1.0 - pow(1.0 - clamp(t, 0.0, 1.0), 3.0);
  vec2 tail = mix(start, head, ease);

  vec2 s = segment(fragCoord, tail, head);
  float radius = mix(0.15, 0.5, s.y) * max(iCurrentCursor.w * 0.4, 4.0);
  float shape = 1.0 - smoothstep(radius - 1.0, radius + 1.0, s.x);

  float alpha = shape * (1.0 - ease) * MAX_ALPHA;
  fragColor.rgb = mix(fragColor.rgb, iCurrentCursorColor.rgb, alpha);
}
