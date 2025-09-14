__precompile__()

using Plots; inspectdr()
using DataFrames, XLSX, CSV
sitepath = joinpath("..", "site_model.jl")
include(sitepath)
using .site

config = "3R6_dilution_with_mu"
Qmax = 1.8 # [m3/s]
μ = 0.9555

# Read pond dimensions and results
root = abspath(joinpath(@__DIR__, ".."))
path_pond_dim = joinpath(root, "Ponds_dimensions.xlsx")
ponds_df = DataFrame(XLSX.readtable(path_pond_dim, "Sizes"))

# Read the pond configuation with its corresponding rules from the `Configuration` folder
path = abspath(joinpath(@__DIR__, "..", "Configuration", config))
init_path = joinpath(path, "Initial_conditions.csv")
inputs_path = joinpath(path, "Inputs.xlsx")

# Assemble the pond network
n = site.Network([], Dict{String, site.Pond}(), [])
inputs = site.getInputs(inputs_path)
site.setupPonds(n, init_path, inputs)

# Create connection of interest
source = n.pond_lookup["Outdoor2_1"]
sink = n.pond_lookup["Outdoor3_1"]
gate = site.SluiceGate("Sluice", 4, 0.1)
c = site.Connection("Outdoor2_1__Outdoor3_1", source, sink, gate, false)

# Set the volume of the sink pond equal to the empty value to start the transferring
c.sink.vol = c.sink.info.empty_volume

# Transfer
hours = 7
time = hours*3600
function simulate(c, μ, time)
    seconds = zeros(time)
    v1 = zeros(time)
    v2 = zeros(time)
    Q = zeros(time)
    t = 1
    go = true
    # Transferring
    while c.source.vol > c.source.info.empty_volume
        site.sluiceGateTransfer(c)
        seconds[t] = t
        t += 1
    end
    # c.sink.vol_intaken = (c.sink.vol/2) + (c.source.info.empty_volume/2)
    c.sink.vol_intaken = c.sink.info.intake # 5461.99
    vol_dilution = c.sink.vol_intaken*(exp(μ) - 1)
    # println("t: ", t, " Outdoor2: ", c.source.vol, " Outdoor2 Empty threshold: ", c.source.info.empty_volume, " Outdoor3: ", c.sink.vol)
    println("Outdoor3 intaken: ", c.sink.vol_intaken, " To dilute: ", vol_dilution,
            " (intaken + to dilte): ", c.sink.vol_intaken + vol_dilution, " capacity: ", c.sink.info.vol0)
    # Dilution
    while go && t <= time
        c.sink.vol = c.sink.vol + 0.8
        c.source.Qd = 0.8
        # Calculate the volume to dilute
        vol_dilution = c.sink.vol_intaken*(exp(μ) - 1)
        if c.sink.vol > vol_dilution
            c.sink.vol = copy(vol_dilution)
            go = false
        end
        # Update parameters
        seconds[t] = t
        v1[t] = c.source.vol
        v2[t] = c.sink.vol
        Q[t] = c.source.Q
        t += 1
    end
    # return seconds, v1, v2, Q
end

simulate(c, μ, time);

# Plots
# seconds, v1, v2, Q = simulate(c, μ, time);
# plot(seconds[1:t], v2[1:t], linewidth=4, xaxis="t [seconds]", yaxis="Q [m3/s]", label=c.sink.info.name)
# vline!([t], linewidth=4, label="t(transferred)")
#