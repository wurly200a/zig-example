const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const root_mod = b.createModule(.{
        .root_source_file = b.path("main.zig"),
        .target = target,
        .optimize = optimize,
    });

    const exe = b.addExecutable(.{
        .name = "hello",
        .root_module = root_mod,
    });

    // --- ここが重要：C 実装を一緒にコンパイル＆リンクする ---
    exe.addCSourceFile(.{
        .file = b.path("hello.c"),
        .flags = &.{
            "-std=c11",
        },
    });
    exe.addIncludePath(b.path("."));
    exe.linkLibC();
    // ------------------------------------------------------------

    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    if (b.args) |args| run_cmd.addArgs(args);

    const run_step = b.step("run", "Run the app");
    run_step.dependOn(&run_cmd.step);
}
