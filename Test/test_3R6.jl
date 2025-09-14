using Test
using DataFrames, XLSX, CSV
sitepath = joinpath("..", "site_model.jl")
include(sitepath)
using .site

"""
    DESCRIPTION
    Only valid for the 3R6 simulation

    Harvesting
    1) The rate at which we harvest must not be greater than the Outdoor5 capacity divided by the 7h of harvesting we have available.

    Transferring:
    - Empty
        1) The depth and corresponding volume of the transferring pond must equal the input "empty" threshold, e.g., 5[cm].
        2) The depth after transferring must equal the product of the `empty_volume` threshold times the area A.
    - Volume
        1) The intaken volume (vol_filled[end]) should be obtained from the final height times
            its Area (A[n]*z_filled)
        2) The volume that have been transferred must equal the volume that have been
            intaken.
        3) The volume in the filling pond (vol2[end]) must equal its original volume (vol2[1])
            plus everything that have been transferred. (not coded yet)

    Dilution:
    - Depth
        1) The final simulation depth must equal the pond height.
        2) Depth after dilution must equal equal the pond height.
    - Volume
        1) The final simulation volume must equal volume pond capacity.
        2) Volume after dilution must equal volume pond capacity.
"""

config = "3R6"
Qmax = 1.8 # [m3/s]

# Read pond dimensions and results
root = abspath(joinpath(@__DIR__, ".."))
path_pond_dim = joinpath(root, "Ponds_dimensions.xlsx")
ponds_df = DataFrame(XLSX.readtable(path_pond_dim, "Sizes"))

# Read the pond configuation with its corresponding rules from the `Configuration` folder
path = abspath(joinpath(@__DIR__, "..", "Configuration", config))
init_path = joinpath(path, "Initial_conditions.csv")
inputs_path = joinpath(path, "Inputs.xlsx")

# setup the structures that we need at the start
n = site.Network([], Dict{String, site.Pond}(), [])
inputs = site.getInputs(inputs_path)
site.setupPonds(n, init_path, inputs)
site.setupConnections(joinpath(path, "pond-network.csv"), n, inputs)

# Read simulation results
root = abspath(joinpath(@__DIR__, "..","..","Results"))
path = joinpath(root, config*".csv")
df = DataFrame(CSV.read(path, DataFrame))

#|||||||||||||||||||||||||||||||||||||||| TEST ||||||||||||||||||||||||||||||||||||||||||
function test_transferring(n)
    counts = []
    equals = ["Outdoor5_1__Outdoor5_2", "Outdoor5_3__Outdoor5_4", "Outdoor5_5__Outdoor5_6", "Outdoor5_7__Outdoor5_8", "Outdoor5_9__Outdoor5_10",
              "Outdoor5_11__Outdoor5_12", "Outdoor5_13__Outdoor5_14", "Outdoor5_15__Outdoor5_16"]
    for c in n.connections
        start = findfirst(==("T"), df[:, "Gate_"*c.name])
        fin = findlast(==("T"), df[:, "Gate_"*c.name])
        source = c.source.info.name

        if c.sink.info.name != "harvest"
            vol = df[start: fin, "Vol_"*source]
            z = df[start: fin, "Depth_"*source]

            sink = c.sink.info.name
            sinks = site.getEdges(n, source)
            N_connections = length(sinks)
            push!(counts, source)

            println(c.name)
            if count(==(source), counts) == N_connections
                @testset "Empty" begin
                    # 1)
                    @test vol[end] ≈ c.source.empty_volume atol=0.68
                    # 2)
                    @test z[end] ≈ c.source.empty_volume/c.source.info.A0 atol=1e-2
                end
                if N_connections == 1 && c.name ∉ ["Outdoor4_1__Outdoor5_1", "Outdoor4_2__Outdoor5_3"]
                    vol_temp = df[start:fin, "Vol_"*sink]
                    vol_filled_ponds = vol_temp[end] - vol_temp[1]
                    @testset "Volumes" begin
                        # 1)
                        @test vol[end] ≈ z[end]*c.source.info.A0 atol=1e-7
                        # 2)
                        @test vol[1] - vol[end] ≈ vol_filled_ponds atol=1e-6
                    end
                end
            else
                if c.name ∈ equals
                    vol_temp = df[start:fin, "Vol_"*sink]
                    vol_filled_ponds = vol_temp[end] - vol_temp[1]
                    @testset "Volumes" begin
                        @test abs(vol[1] - vol[end]) ≈ vol_filled_ponds atol=15 # [m3]
                    end
                end
            end
        else
            Q = df[start: fin, "Q_"*source]
            for t in eachindex(Q)
                @testset "Harvesting" begin
                   @test Q[t] ≈ c.source.info.vol0/(7*3600) atol=0.68
                end
            end
        end
    end
end

function test_dilution(n, Qmax)
    for p in n.ponds
        println(p.info.name)
        # Ignore G0
        if p.info.name == "G0" continue end
        name = p.info.name
        start = findfirst(>(0.0), df[:, "Dilution_"*name])
        fin = findlast(>(0.0), df[:, "Dilution_"*name])
    
        # Get Depths and Volumes
        vol = df[start: fin, "Vol_"*name]
        z = df[start: fin, "Depth_"*name]
        Qd = df[start: fin, "Dilution_"*name]

        # The dilution pipe size supports: Q_real = vol0/15min
        Qreal = p.info.vol0/900

        @testset "Dilution" begin
            @testset "Depth" begin
                @test z[end] == p.info.z0
            end
            @testset "Volume" begin
                @test vol[end] == p.info.vol0
            end
            @testset "Qd" begin
                @test maximum(Qd) < Qmax || maximum(Qreal)
            end
        end
    end
end

test_transferring(n)
test_dilution(n, Qmax)