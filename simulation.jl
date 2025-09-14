__precompile__()

using DataFrames, CSV, XLSX, JSON, OrderedCollections
using Dates
using BenchmarkTools
include("site_model.jl")
using .site

#||||||||||||||||||||||||||||||||||||| INPUTS ||||||||||||||||||||||||||||||||||||||||
start_datetime = Dates.DateTime(2023,01, 01, 02, 0,0)
strain = "C"
site_size = "3ha"
config = "jp"                                   # The name of the experiment to run
Qmax = 0.2580                                   # The flow rate available in the main intake pipeline (3ha Demonstration site = 0.258 [m³/s])
seconds_per_phase = 86400                       # Number of seconds per phase (86400 = 24 hours)

days = 1.0                                      # Number of days to simulate (0.5 = 12 hours)
#|||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||

# The time checkpoints at which we update the setpoints
checkpoints = map(x -> Int(x*seconds_per_phase), 1:days)     # Checkpoints for multiple days cycle
time = checkpoints[end]                                      # Total number of seconds per cycle

# Read the pond configuation with its corresponding rules from the `Configuration` folder
root = @__DIR__
path = joinpath(root, "Strain", strain, site_size, config)

init_path = joinpath(path, "Initial_conditions.csv")
inputs_path = joinpath(path, "Inputs.xlsx")
include(joinpath(path, "Rules.jl"))
using .rules

site.getRulesPath(joinpath(path, "Rules.jl"))

# setup the structures that we need at the start
n = site.Network([], Dict{String, site.Pond}(), [], Dict{String, Int64}())
B, Qd, use_overflow, ponds = site.setupPonds(n, init_path, inputs_path)
site.setupConnections(joinpath(path, "pond-network.csv"), n, B, strain)
d = site.initResultVariables(time + 1, n)
df = DataFrame(d)
set = site.getSetpoints(n)
#
function simulate(n::site.Network, strain::String, Qmax::Float64, Qd::Dict{Any, Any}, df::DataFrame, checkpoints::Array{Int64,1}, start_datetime::Dates.DateTime)
    # Initialise setpoints and variables
    set = site.getSetpoints(n)
    state = site.initialiseState(n)
    bleeding = false
    t = 1
    day = 1
    tmax = size(df,1) + 1

    while t < tmax
        # Check if transferring and/or dilution conditions are met
        transferring_gates = site.transfer(n, state, set, t)
        # if bleeding
        #     site.setupBleeding(n, state, set)
        # end
        no, no2 = site.dilute(n, state, set, Qmax, Qd, strain)
        bleeding = site.updateState(n, state, set, strain, t)
        site.saveResults(t, n, df, checkpoints, day)

        # Open last ponds gates after 24 hours (86400 seconds)
        if t in checkpoints
            df = first(df, t)
            rulesjson, productivity, transferring_summary, dilution_summary, vol_summary = site.getSimulationSummary(df, n, start_datetime, day)
            XLSX.writetable(config*"_day"*string(day)*"_times.xlsx", "Transferring" => transferring_summary,
                            "Dilution" => dilution_summary, "Volumes" => vol_summary)
            d = Dict()
            d["ponds"] = reverse(ponds)
            d["rules"] = rulesjson
            d["productivity"] = productivity

            results_file = strain*"_"*config*"_d"*string(day)*".csv"
            # Write JSON header and save
            open(results_file, "w") do f
                write(f, "###HEADER\n")
                write(f, JSON.json(d))
                write(f, "\n###ENDHEADER\n")
                CSV.write(f, df, writeheader=true, append=true)
            end
            day = day + 1
            set = site.nextDay(n, state)
            bleeding = site.bleedingRequired(n, state, set, strain)
            # Erase df to save the next day values
            d = site.initResultVariables(checkpoints[1], n)
            df = DataFrame(d)
        end
        t += 1
    end
    return first(df, t-1)
end

sim_time = @elapsed df = simulate(n, strain, Qmax, Qd, df, checkpoints, start_datetime);
println("\nComputational time: ", sim_time, "(s) ", sim_time/60, "(min) ", sim_time/3600, "(h)")
#=
=#