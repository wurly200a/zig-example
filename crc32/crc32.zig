const std = @import("std");

fn makeCrc32Table() [256]u32 {
    // comptime で 256*8 ループするので quota を上げる
    @setEvalBranchQuota(10000);

    var table: [256]u32 = undefined;
    var i: usize = 0;
    while (i < 256) : (i += 1) {
        var c: u32 = @intCast(i);
        var k: u32 = 0;
        while (k < 8) : (k += 1) {
            if ((c & 1) != 0) {
                c = 0xEDB88320 ^ (c >> 1);
            } else {
                c >>= 1;
            }
        }
        table[i] = c;
    }
    return table;
}

// const 初期化は comptime で評価される
const CRC32_TABLE = makeCrc32Table();

fn crc32(bytes: []const u8) u32 {
    var c: u32 = 0xFFFF_FFFF;
    for (bytes) |b| {
        const idx: u8 = @intCast((c ^ b) & 0xFF);
        c = CRC32_TABLE[idx] ^ (c >> 8);
    }
    return ~c;
}

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    var stdout_buf: [1024]u8 = undefined;
    var stdout_writer = std.fs.File.stdout().writer(&stdout_buf);
    const stdout = &stdout_writer.interface;

    var stderr_buf: [1024]u8 = undefined;
    var stderr_writer = std.fs.File.stderr().writer(&stderr_buf);
    const stderr = &stderr_writer.interface;

    if (args.len != 2) {
        try stderr.print("Usage: {s} <file>\n", .{args[0]});
        try stderr.flush();
        return error.InvalidArgs;
    }

    const path = args[1];

    var file = try std.fs.cwd().openFile(path, .{});
    defer file.close();

    const data = try file.readToEndAlloc(allocator, 1024 * 1024 * 256);
    defer allocator.free(data);

    const sum = crc32(data);

    try stdout.print("{s}: 0x{X:0>8}\n", .{ path, sum });
    try stdout.flush();
}
