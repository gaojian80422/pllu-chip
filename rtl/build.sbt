ThisBuild / version      := "0.1.0"
ThisBuild / scalaVersion := "2.12.18"
ThisBuild / organization := "com.pllu"

resolvers += "jitpack" at "https://jitpack.io"

val spinalVersion    = "1.12.0"
val spinalCore       = "com.github.spinalhdl" %% "spinalhdl-core" % spinalVersion
val spinalLib        = "com.github.spinalhdl" %% "spinalhdl-lib"  % spinalVersion
val spinalIdslPlugin = compilerPlugin(
  "com.github.spinalhdl" %% "spinalhdl-idsl-plugin" % spinalVersion
)

// VexRiscv commit that uses SpinalHDL 1.12.0 (2025-04-16)
val vexRiscv = "com.github.SpinalHDL" % "VexRiscv" % "509b330391"

lazy val plluChip = (project in file("."))
  .settings(
    name := "pllu-t1",
    libraryDependencies ++= Seq(spinalCore, spinalLib, spinalIdslPlugin, vexRiscv),
  )

fork := true
