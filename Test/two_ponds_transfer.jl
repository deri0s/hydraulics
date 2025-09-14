__precompile__()

using Plots; inspectdr()
using DataFrames, CSV
using Printf
sitepath = joinpath("..", "site_model.jl")
include(sitepath)
using .site


#||||||||||||||||||||||||||||||||||||| INPUTS ||||||||||||||||||||||||||||||||||||||||
layers = ["G0", "G1", "G2", "G3", "G4", "Clean1", "Clean2", "Clean3", "Clean4",
          "Outdoor1", "Outdoor2", "Outdoor3", "Outdoor4", "Outdoor5"]
B = [0.008, 0.015, 0.032, 0.06, 0.14, 0.75, 1.0, 1.0, 2.0, 4.0, 4.0, 4.0, 4.0, 2.0]
# B = [10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 15.0, 20.0]

# Assemble Sluice Gate width dimensions
gates = Dict{String, Float64}()
for i in eachindex(layers)
    gates[layers[i]] = B[i]
end

#####
# setup the structures that we need at the start
n = site.Network([], Dict{String, site.Pond}(), [])
site.setupPonds(n, "Test/Initial_conditions_two_ponds_transfer.csv")

# Assemble the connection under study
source = n.pond_lookup["Outdoor5_1"]
sink = n.pond_lookup["Outdoor5_2"]
gate = site.SluiceGate("Sluice Gate", B[end], 1)
c = site.Connection("Outdoor5_1__Outdoor5_2", source, sink, gate, false)

# Set the volume of the sink pond equal to the empty value to start the transferring
c.sink.vol = 0.0
c.sink.z = 0.0

# Transfer
hours = 6
time = hours*3600
function simulate(c, time)
    seconds = zeros(time)
    v1 = zeros(time)
    v2 = zeros(time)
    Q = zeros(time)
    t = 1
    go = true
    tmax = time
    while go && t <= tmax
        site.sluiceGateTransfer(c)
        # Update parameters
        seconds[t] = t
        v1[t] = c.source.vol
        v2[t] = c.sink.vol
        Q[t] = c.source.Q
        t += 1
    end
    return seconds, v1, v2, Q
end

seconds, v1, v2, Q = simulate(c, time)
t = findfirst(<=(c.source.empty_volume), v1)

# Plots
# Volumes
#  plot(seconds, v1, linewidth=4, label=c.source.info.name)
#  plot!(seconds, v2, linewidth=4, xaxis="t [seconds]", yaxis="Vol [m3]", label=c.sink.info.name)
 plot(seconds, Q, linewidth=4, xaxis="t [seconds]", yaxis="Q [m3/s]", label=c.sink.info.name)
 vline!([t], linewidth=4, label="t(transferred)")
#  hline!(c.source.empty_volume, linewidth=4, label="10[cm] volume")

# df = DataFrame(time=seconds, v1=v1, v2=v2)
# CSV.write("two_ponds_output.csv", df)