IVERILOG ?= iverilog
VVP ?= vvp
YOSYS ?= yosys
BUILD ?= /tmp/rtl-fixture-parcel-overlay
SUBJECT ?= a
TB := tests/fixture_tb.v
LINK := fixtures/fixture_link.v
SAMPLE := fixtures/$(SUBJECT).txt
.PHONY: test synth observe
$(BUILD):
	mkdir -p "$@"
$(BUILD)/fixture.vvp: $(TB) $(LINK) | $(BUILD)
	$(IVERILOG) -g2012 -Wall -s fixture_tb -o "$@" $(LINK) $(TB)
observe: $(BUILD)/fixture.vvp
	$(VVP) "$(BUILD)/fixture.vvp" +trace=$(SAMPLE) +vcd=$(BUILD)/$(SUBJECT).vcd
test: $(BUILD)/fixture.vvp
	$(VVP) "$(BUILD)/fixture.vvp" +trace=fixtures/a.txt
	$(VVP) "$(BUILD)/fixture.vvp" +trace=fixtures/b.txt
synth: | $(BUILD)
	$(YOSYS) -Q -q -p 'read_verilog $(LINK); hierarchy -check -top fixture_link; proc; select -assert-none t:$$dlatch; synth -top fixture_link; check -assert; write_json $(BUILD)/fixture.json'
