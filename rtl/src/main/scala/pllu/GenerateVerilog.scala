package pllu

import spinal.core._

object GenerateVerilog extends App {
  val cfg = PlluConfig.asic
  SpinalConfig(
    mode = Verilog,
    targetDirectory = "gen",
    defaultClockDomainFrequency = FixedFrequency(500 MHz)
  ).generate(new FeedbackMux(cfg))
}
