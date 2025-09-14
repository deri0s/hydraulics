__precompile__()

using DataFrames, CSV, XLSX, JSON, OrderedCollections
using Dates
using BenchmarkTools
include("site_model.jl")
using .site

#||||||||||||||||||||||||||||||||||||| INPUTS ||||||||||||||||||||||||||||||||||||||||
start_datetime = Dates.DateTime(2023,01, 01, 02, 0,0)
strain = "Duna"
site_size = "10ha"
config = "standard"
sim_name = "d1"                 # The name of the produced file
Qmax = 1.80  # [m3/s]                           # The flow rate available in the main intake pipeline (10ha Demonstration site = 0.416 [m³/s])
days = 2.0                                      # Number of days to simulate (0.5 = 12 hours)
checkpoints = map(x -> Int(x*29000), 1:days)    # Checkpoints to open the last ponds gates (86400 = 24 hours)
time = 45000                                    # Seconds in a day
#|||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||

# Read the pond configuation with its corresponding rules from the `Configuration` folder
root = @__DIR__
path = joinpath(root, "Strain", strain, site_size, config)

init_path = joinpath(path, "Initial_conditions.csv")
inputs_path = joinpath(path, "Inputs.xlsx")
include(joinpath(path, "Rules.jl"))
using .rules

# setup the structures that we need at the start
n = site.Network([], Dict{String, site.Pond}(), [], Dict{String, Int64}())
B, Qd, use_overflow, use_bleed, ponds = site.setupPonds(n, init_path, inputs_path)
site.setupConnections(joinpath(path, "pond-network.csv"), n, B, strain)
d = site.initResultVariables(time, n)
df = DataFrame(d)

# Initialise setpoints and variables
set = site.getSetpoints(n)
state = site.initialiseState(n)
#
function simulate(n::site.Network, strain::String, Qmax::Float64, Qd::Dict{Any, Any}, set::Dict, state::Dict, df::DataFrame, use_bleed::Bool, checkpoints::Array{Int64,1}, start_datetime::Dates.DateTime)
    t = 1
    day = 1
    tmax = size(df,1)
    while t <= tmax
        # Check if transferring and/or dilution conditions are met
        transferring_gates = site.transfer(n, state, set, use_bleed, day, t)
        dilution_gates = site.dilute(n, state, set, Qmax, Qd, use_bleed, day, t)[end]
        site.updateState(n, state, set)
        # Save sim results in the DataFrame df
        site.saveResults(t, n, df, use_bleed, day)

        # Open last ponds gates after 24 hours (86400 seconds)
        if t in checkpoints
            #=
            df = first(df, t-1)
            rulesjson, productivity, transferring_summary, dilution_summary = site.getSimulationSummary(df, n, start_datetime)
            # XLSX.writetable("day"*day*"_simulation_times.xlsx", "Transferring" => transferring_summary,
            #                 "Dilution" => dilution_summary)
            d = Dict()
            d["ponds"] = reverse(ponds)
            d["rules"] = rulesjson
            d["productivity"] = productivity

            results_file = strain*"_"*site_size*"_d"*string(day)*".csv"
            # Write JSON header and save
            open(results_file, "w") do f
                write(f, "###HEADER\n")
                write(f, JSON.json(d))
                write(f, "\n###ENDHEADER\n")
                CSV.write(f, df, writeheader=true, append=true)
            end
            =#
            day = day + 1
            set = site.nextDay(n, state, day)
            state["day"] = day
        end
        # if t == 29001
        #     println("day: ", day, " Outdoor5_3 diluted: ", state["Outdoor5_3__diluted"], " post-dilution: ", set["Outdoor5_3__post-dilution"], " vol: ", state["Outdoor5_3__volume"])
        # end
        t += 1
    end
    return first(df, t-1)
end

#
#||||||||||||||||||||||||||||||||||||||| SIMULATION ALL DAYS |||||||||||||||||||||||||||||||||||||||
sim_time = @elapsed df = simulate(n, strain, Qmax, Qd, set, state, df, use_bleed, checkpoints, start_datetime);
println("\nComputational time: ", sim_time, "(s) ", sim_time/60, "(min) ", sim_time/3600, "(h)")
# Save results in a CSV
results_file = strain*"_"*site_size*"_"*config*"_"*sim_name*".csv"
# CSV.write(results_file, df)
#
rulesjson, productivity, transferring_summary, dilution_summary = site.getSimulationSummary(df, n, start_datetime)
# Temporary spreadsheet
# XLSX.writetable("Day1_simulation_times.xlsx", "Transferring" => transferring_summary,
#                 "Dilution" => dilution_summary)
d = Dict()
d["ponds"] = reverse(ponds)
d["rules"] = rulesjson
d["productivity"] = productivity
# Convert to JSON and save
open(results_file, "w") do f
    write(f, "###HEADER\n")
    write(f, JSON.json(d))
    write(f, "\n###ENDHEADER\n")
    CSV.write(f, df, writeheader=true, append=true)
end
#=
=#