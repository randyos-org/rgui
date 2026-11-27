const std = @import("std");

const rstd = @import("rstd");
const RgbaImage = rstd.rgl.RgbaImage;
const color = rstd.rgl.color;
const RGBA = color.RGBA;

const icon_rgba = @embedFile("icon.rgba");

pub const data: RgbaImage = .{
    .width = 32,
    .height = 32,
    // icon.rgba holds each pixel's bytes in field order (`writeRawFile`), which
    // is packed RGBA's layout unless `color.swapped`: reinterpret rather than
    // copy, or reorder at compile time. @constCast is safe here: this data is
    // only ever read, never written back through RgbaImage's (necessarily
    // mutable) []RGBA.
    .data = if (color.swapped) @constCast(&native) else @alignCast(@constCast(rstd.bytes.viewAsSlice(RGBA, icon_rgba))),
};

/// icon.rgba's pixels, reordered for a big-endian target.
const native = blk: {
    const view = rstd.bytes.viewAsSlice(RGBA, icon_rgba);
    @setEvalBranchQuota(4 * view.len);
    var out: [view.len]RGBA = undefined;
    for (&out, view) |*o, p| o.* = p.toNative();
    break :blk out;
};
