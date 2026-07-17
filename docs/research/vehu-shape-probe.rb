#!/usr/bin/env ruby
# frozen_string_literal: true

# VEHU Shape Probe
#
# Connects to the local WorldVistA VEHU container and probes a curated set of
# VistA RPCs to validate the shared-field assumptions documented in
# `va-vs-ihs-fileman-structures.md`. This script is intentionally read-only and
# uses synthetic development credentials bundled with VEHU.
#
# Run from the workspace root:
#   RBENV_VERSION=4.0.5 VISTA_RPC_ENV=development \
#     bundle exec ruby docs/research/vehu-shape-probe.rb
#
# Output: `docs/research/vehu-shape-probe-report.md`

$LOAD_PATH.unshift File.expand_path("../../rpms-rpc/lib", __dir__)

require "rpms_rpc/client"
require "rpms_rpc/cia_client"
require "date"

HOST = ENV.fetch("VEHU_HOST", "127.0.0.1")
PORT = ENV.fetch("VEHU_PORT", "9430").to_i
ACCESS = ENV.fetch("VEHU_ACCESS_CODE", "PRO1234")
VERIFY = ENV.fetch("VEHU_VERIFY_CODE", "PRO1234!!")
CONTEXT = "OR CPRS GUI CHART"
DFN = ENV.fetch("VEHU_DFN", "100022")
# Bundled demo patients with domain data 100022 lacks:
# 100001 has problem-list entries; 69 has radiology exams.
PROBLEMS_DFN = ENV.fetch("VEHU_PROBLEMS_DFN", "100001")
RAD_DFN = ENV.fetch("VEHU_RAD_DFN", "69")
FROM_DATE = ENV.fetch("VEHU_FROM", "2990101")
TO_DATE = ENV.fetch("VEHU_TO", "3991231")
ALLERGY_IEN = ENV.fetch("VEHU_ALLERGY_IEN", "638")
CONSULT_IEN = ENV.fetch("VEHU_CONSULT_IEN", "632")

REPORT_PATH = File.expand_path("vehu-shape-probe-report.md", __dir__)

Probe = Struct.new(:name, :params, :category, :shape_note, keyword_init: true)

PROBES = [
  Probe.new(name: "XUS GET USER INFO", params: [], category: "user", shape_note: "User demographics / New Person #200"),
  Probe.new(name: "ORWU USERINFO", params: [], category: "user", shape_note: "Current user info / New Person #200"),
  Probe.new(name: "ORWU NEWPERS", params: ["A", 1], category: "user", shape_note: "Provider search / New Person #200"),
  Probe.new(name: "ORWPT LIST ALL", params: ["A", "1"], category: "patient", shape_note: "Patient search / PATIENT #2"),
  Probe.new(name: "ORWPT SELECT", params: [DFN], category: "patient", shape_note: "Patient demographics / PATIENT #2"),
  Probe.new(name: "ORWPT ID INFO", params: [DFN], category: "patient", shape_note: "Patient identifier projection / PATIENT #2"),
  Probe.new(name: "ORWPT FULLSSN", params: ["000000000"], category: "patient", shape_note: "SSN lookup / PATIENT #2"),
  Probe.new(name: "ORWPT DIEDON", params: [DFN], category: "patient", shape_note: "Deceased date / PATIENT #2"),
  Probe.new(name: "ORWPT APPTLST", params: [DFN], category: "patient", shape_note: "Appointments / PATIENT #2"),
  Probe.new(name: "ORQQAL LIST", params: [DFN], category: "orders", shape_note: "Allergies / ORDER-ish file"),
  Probe.new(name: "ORQQAL DETAIL", params: [DFN, ALLERGY_IEN], category: "orders", shape_note: "Allergy detail / Patient Allergies #120.8"),
  # LIST^ORQQPL requires STATUS ("A"/"I"/"" all); omitting it is an M UNDEF error.
  Probe.new(name: "ORQQPL LIST", params: [PROBLEMS_DFN, ""], category: "orders", shape_note: "Problem list / Patient care data"),
  Probe.new(name: "ORQQPL PROBLEM LIST", params: [DFN], category: "orders", shape_note: "Problem list alternate / Patient care data"),
  # LIST^ORQQPS requires ORSTRTDT/ORSTOPDT ("" = current profile); omitting them is an M UNDEF error.
  Probe.new(name: "ORQQPS LIST", params: [DFN, "", ""], category: "pharmacy", shape_note: "Pharmacy orders / PRESCRIPTION #52"),
  Probe.new(name: "ORQQVI VITALS", params: [DFN], category: "vitals", shape_note: "Vitals / V Measurement"),
  Probe.new(name: "ORQQCN LIST", params: [DFN], category: "consults", shape_note: "Consult list / REQUEST CONSULTATION #123"),
  Probe.new(name: "ORQQCN GET CONSULT", params: [CONSULT_IEN], category: "consults", shape_note: "Consult detail / REQUEST CONSULTATION #123"),
  Probe.new(name: "ORWRP TYPES", params: [], category: "reports", shape_note: "Report types"),
  # SELECT^LR7OGM inverts SDATE/EDATE itself and iterates reverse-chronologically:
  # the FIRST date param must be the most recent. Forward order returns "No Data Found".
  Probe.new(name: "ORWLRR INTERIM", params: [DFN, TO_DATE, FROM_DATE], category: "labs", shape_note: "Lab interim report text / ORWLRR.m INTERIM"),
  Probe.new(name: "ORWLRR INTERIMS", params: [DFN, TO_DATE, FROM_DATE, ""], category: "labs", shape_note: "Lab result list by tests / ORWLRR.m INTERIMS"),
  Probe.new(name: "ORWLRR CUMULATIVE", params: [DFN, TO_DATE, FROM_DATE], category: "labs", shape_note: "Cumulative lab report / ORWLRR.m"),
  Probe.new(name: "ORWLRR LAB REPORT", params: ["#{DFN}^1"], category: "labs", shape_note: "Legacy lab report list"),
  Probe.new(name: "ORWLRR LAB REPORTS", params: [DFN], category: "labs", shape_note: "Legacy lab report menu"),
  Probe.new(name: "ORWLR REPORT LISTS", params: [], category: "labs", shape_note: "Available lab report types / ORWLR.m LIST"),
  Probe.new(name: "ORWLR REPORT TEXT", params: ["#{DFN}^CUMULATIVE^30^1"], category: "labs", shape_note: "Cumulative lab report text / ORWLR.m RPT"),
  Probe.new(name: "ORWRP REPORT TEXT", params: ["#{DFN}^CUMULATIVE^30^1"], category: "labs", shape_note: "Generic report text / ORWRP.m"),
  Probe.new(name: "ORWRP GET REPORT", params: ["#{DFN}^CUMULATIVE"], category: "labs", shape_note: "Generic report retrieval / ORWRP.m"),
  Probe.new(name: "ORWRA REPORT LIST", params: [RAD_DFN], category: "radiology", shape_note: "Radiology reports"),
  Probe.new(name: "ORWRA IMAGING EXAMS1", params: [RAD_DFN], category: "radiology", shape_note: "Imaging exams"),
].freeze

def sanitize_sample(line, category)
  # Redact likely name fields by replacing alphabetic runs with [NAME].
  # This is a coarse heuristic for synthetic container data only.
  line = line.to_s
  if category == "patient" || category == "user"
    line.gsub(/[A-Z][A-Z,\-]+[A-Z]/, "[NAME]")
  else
    line
  end
end

def probe(client, probe, report)
  result = client.call_rpc(probe.name, *probe.params)

  if result.is_a?(Array) && result.length == 1 && result[0].to_s.include?("doesn't exist")
    report << { name: probe.name, status: :missing, detail: result[0].to_s.strip, category: probe.category }
    return
  end

  if result.is_a?(Array) && result[0].to_s.start_with?("\x16")
    report << { name: probe.name, status: :error, detail: result[0].to_s.strip, category: probe.category }
    return
  end

  lines = result.is_a?(Array) ? result : [result]
  first_line = lines.first.to_s
  pieces = first_line.split("^").length

  report << {
    name: probe.name,
    status: :ok,
    lines: lines.length,
    pieces: pieces,
    sample: sanitize_sample(first_line, probe.category),
    category: probe.category,
    shape_note: probe.shape_note
  }
rescue StandardError => e
  report << { name: probe.name, status: :exception, detail: e.message, category: probe.category }
end

def generate_report(results, duration)
  ok = results.count { |r| r[:status] == :ok }
  missing = results.count { |r| r[:status] == :missing }
  errors = results.count { |r| r[:status] == :error || r[:status] == :exception }

  lines = []
  lines << "# VEHU Shape Probe Report"
  lines << ""
  lines << "- **Host:** `#{HOST}:#{PORT}`"
  lines << "- **Context:** `#{CONTEXT}`"
  lines << "- **Generated:** `#{DateTime.now.iso8601}`"
  lines << "- **Duration:** `#{duration.round(2)}s`"
  lines << "- **Summary:** #{ok} OK, #{missing} missing, #{errors} errors"
  lines << ""
  lines << "## Results by category"
  lines << ""

  results.group_by { |r| r[:category] }.each do |category, rs|
    lines << "### #{category.capitalize}"
    lines << ""
    lines << "| RPC | Status | Lines | Pieces | Sample |"
    lines << "|-----|--------|-------|--------|--------|"
    rs.each do |r|
      if r[:status] == :ok
        sample = r[:sample].length > 80 ? "#{r[:sample][0..79]}..." : r[:sample]
        lines << "| #{r[:name]} | #{r[:status]} | #{r[:lines]} | #{r[:pieces]} | `#{sample}` |"
      else
        detail = r[:detail].to_s.length > 80 ? "#{r[:detail].to_s[0..79]}..." : r[:detail]
        lines << "| #{r[:name]} | #{r[:status]} | - | - | `#{detail}` |"
      end
    end
    lines << ""
  end

  lines << "## Interpretation notes"
  lines << ""
  lines << "- **Missing RPCs** are not registered to the `#{CONTEXT}` option on this VEHU image."
  lines << "  They may be available under a different option or in a different VistA/RPMS build."
  lines << "- **Error responses** may indicate missing parameters, missing data, or insufficient"
  lines << "  context. They do not necessarily mean the RPC does not exist."
  lines << "- **Sample values** are redacted with a coarse heuristic (`[NAME]` replaces uppercase"
  lines << "  alphabetic runs) to avoid embedding synthetic-but-person-like strings in the repo."
  lines << "- This probe validates RPC reachability and rough delimited shape only. It does not"
  lines << "  prove field-level equivalence between VA and IHS FileMan data dictionaries."
  lines << ""
  lines << "## References"
  lines << ""
  lines << "- `docs/research/va-vs-ihs-fileman-structures.md`"
  lines << "- `docs/research/docker-vista-setup.md`"
  lines << ""

  lines.join("\n")
end

def main
  client = RpmsRpc::CiaClient.new(host: HOST, port: PORT)
  client.connect
  auth = client.authenticate(ACCESS, VERIFY)
  raise "Authentication failed: #{auth.inspect}" unless auth[:success]

  client.create_context(CONTEXT)

  results = []
  started = Time.now

  PROBES.each do |p|
    probe(client, p, results)
  end

  duration = Time.now - started
  client.disconnect

  report = generate_report(results, duration)
  File.write(REPORT_PATH, report)

  puts "Wrote report to #{REPORT_PATH}"
  puts "Summary: #{results.count { |r| r[:status] == :ok }} OK, #{results.count { |r| r[:status] == :missing }} missing, #{results.count { |r| r[:status] != :ok && r[:status] != :missing }} errors"
end

main
