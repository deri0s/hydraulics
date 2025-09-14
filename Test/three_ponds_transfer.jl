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
# B = [0.008, 0.015, 0.032, 0.06, 0.14, 0.75, 1.0, 1.0, 2.0, 4.0, 4.0, 4.0, 4.0, 2.0]
B = [10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 15.0, 20.0]

# Assemble Sluice Gate width dimensions
gates = Dict{String, Float64}()
for i in eachindex(layers)
    gates[layers[i]] = B[i]
end

#####
# setup the structures that we need at the start
n = site.Network([], Dict{String, site.Pond}(), [])
site.setupPonds(n, "Test/Initial_conditions_three_ponds_transfer.csv")

# Assemble the connection under study
o5_1 = n.pond_lookup["Outdoor5_1"]
o5_2 = n.pond_lookup["Outdoor5_2"]
o5_3 = n.pond_lookup["Outdoor5_3"]
gate1 = site.VerticalGate("Vertical Gate", B[1])
gate2 = site.VerticalGate("Vertical Gate", B[1])
o5_1__o5_2 = site.Connection("Outdoor5_1__Outdoor5_2", o5_1, o5_2, gate1, false)
o5_2__o5_3 = site.Connection("Outdoor5_2__Outdoor5_3", o5_2, o5_3, gate2, false)

# Transfer
# there are some assumptions here about the connection objects 
# and their `source` and `sink` members
time = 700
function simulate(c1, c2, time)
    seconds = zeros(time)
    @assert c1.sink == c2.source "expect a chain of connections"
    v1 = zeros(time)
    v2 = zeros(time)
    v3 = zeros(time)
    t = 1
    tmax = time
    while t <= tmax
        site.verticalGateTransfer(c1)
        site.verticalGateTransfer(c2)
        # Update parameters
        seconds[t] = t
        v1[t] = c1.source.vol
        v2[t] = c1.sink.vol # same as c2.source
        v3[t] = c2.sink.vol
        t += 1
    end
    return seconds, v1, v2, v3
end

seconds, v1, v2, v3 = simulate(o5_1__o5_2, o5_2__o5_3, time)
# t = findfirst(<=(c.source.empty_volume), v1)

# Plots
# Volumes
 #plot(seconds, v1, linewidth=4, label=c.source.info.name)
 #plot!(seconds, v2, linewidth=4, xaxis="t [seconds]", yaxis="Vol [m3]", label=c.sink.info.name)
#  vline!([t], linewidth=4, label="t(transferred")

df = DataFrame(time=seconds, v1=v1, v2=v2, v3=v3)
CSV.write("three_ponds_output.csv", df)