from PIL import Image, ImageDraw
import numpy as np

def solve_affine_dst_to_src(canvas_pts, tex_pts):
    A = np.array([[cx, cy, 1.0] for (cx, cy) in canvas_pts])
    tx = np.array([tp[0] for tp in tex_pts], dtype=float)
    ty = np.array([tp[1] for tp in tex_pts], dtype=float)
    abc = np.linalg.solve(A, tx)
    defg = np.linalg.solve(A, ty)
    return (abc[0], abc[1], abc[2], defg[0], defg[1], defg[2])

def warp_face(texture, canvas_size, ul, ur, ll):
    S = texture.size[0]
    tex_pts = [(0, 0), (S, 0), (0, S)]
    coeffs = solve_affine_dst_to_src([ul, ur, ll], tex_pts)
    return texture.transform(canvas_size, Image.AFFINE, coeffs, resample=Image.NEAREST)

def make_face_mask(size, poly):
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).polygon(poly, fill=255)
    return mask

def shade(im, factor):
    r, g, b, a = im.split()
    r = r.point(lambda v: min(255, int(v * factor)))
    g = g.point(lambda v: min(255, int(v * factor)))
    b = b.point(lambda v: min(255, int(v * factor)))
    return Image.merge("RGBA", (r, g, b, a))

def render_iso_cube(texture_path, s=400, height_ratio=1.0, pad=30):
    tex = Image.open(texture_path).convert("RGBA")
    h = s * height_ratio

    W = int(s * 2 + pad * 2)
    H = int(s * 1.0 + h + pad * 2)
    canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))

    cx = W / 2
    top_y = pad

    P_top = (cx, top_y)
    P_left = (cx - s, top_y + s / 2)
    P_right = (cx + s, top_y + s / 2)
    P_center = (cx, top_y + s)
    P_bl = (cx - s, top_y + s / 2 + h)
    P_br = (cx + s, top_y + s / 2 + h)
    P_bottom = (cx, top_y + s + h)

    # TOP face
    top_size = (W, H)
    top_face = warp_face(tex, top_size, P_left, P_top, P_center)
    top_face = shade(top_face, 1.18)
    top_mask = make_face_mask(top_size, [P_top, P_right, P_center, P_left])

    # LEFT face
    left_face = warp_face(tex, top_size, P_left, P_center, P_bl)
    left_face = shade(left_face, 0.82)
    left_mask = make_face_mask(top_size, [P_left, P_center, P_bottom, P_bl])

    # RIGHT face
    right_face = warp_face(tex, top_size, P_center, P_right, P_bottom)
    right_face = shade(right_face, 0.58)
    right_mask = make_face_mask(top_size, [P_center, P_right, P_br, P_bottom])

    canvas.paste(top_face, (0, 0), top_mask)
    canvas.paste(left_face, (0, 0), left_mask)
    canvas.paste(right_face, (0, 0), right_mask)

    # crisp dark outline around the whole cube silhouette for pixel-art pop
    outline = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    od = ImageDraw.Draw(outline)
    hexagon = [P_top, P_right, P_br, P_bottom, P_bl, P_left]
    od.polygon(hexagon, outline=(10, 10, 14, 255), width=6)
    canvas = Image.alpha_composite(canvas, outline)

    return canvas

if __name__ == "__main__":
    cube = render_iso_cube("/Users/leon/claude/idle game/assets/ore-diamond.png", s=350, height_ratio=1.0)
    cube.save("iso_diamond_test.png")
    print("saved", cube.size)
