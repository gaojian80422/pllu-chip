ThisBuild / version      := "0.1.0"
ThisBuild / scalaVersion := "2.12.18"
ThisBuild / organization := "com.pllu"

val spinalVersion    = "1.12.0"
val spinalCore       = "com.github.spinalhdl" %% "spinalhdl-core" % spinalVersion
val spinalLib        = "com.github.spinalhdl" %% "spinalhdl-lib"  % spinalVersion
val spinalIdslPlugin = compilerPlugin(
  "com.github.spinalhdl" %% "spinalhdl-idsl-plugin" % spinalVersion
)

lazy val plluChip = (project in file("."))
  .settings(
    name := "pllu-t1",
    libraryDependencies ++= Seq(spinalCore, spinalLib, spinalIdslPlugin),
  )

fork := true
