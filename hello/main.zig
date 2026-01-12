const std = @import("std");

// Cの typedef void (*value_cb)(uint32_t, void*) に対応
const ValueCb = *const fn (value: u32, user: ?*anyopaque) callconv(.c) void;

extern fn produce_values(seed: u32, n: usize, cb: ValueCb, user: ?*anyopaque) void;

const State = struct {
    sum: u64 = 0,
    count: usize = 0,
};

fn on_value(value: u32, user: ?*anyopaque) callconv(.c) void {
    if (user) |p| {
        const st: *State = @ptrCast(@alignCast(p));
        st.sum += value;
        st.count += 1;
    }
}

pub fn main() !void {
    var st = State{};
    produce_values(12345, 10, &on_value, &st);

    var stdout_buf: [1024]u8 = undefined;
    var stdout_writer = std.fs.File.stdout().writer(&stdout_buf);
    const out = &stdout_writer.interface;

    try out.print("count={d} sum={d}\n", .{ st.count, st.sum });
    try out.flush();
}
