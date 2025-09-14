__precompile__()

module site

using Test
using Printf
using CSV, XLSX, DataFrames
using OrderedCollections
using Dates

# Use the rules specified in the main (simulation.jl) programme
function getRulesPath(path::String)
    include(path)
    @eval using .rules
end

#||||||||||||||||||||||||||||||||||||| STRUCTURES ||||||||||||||||||||||||||||||||||||||
"""
Parametrise by types to have access to specific hierarchy methods and structures
"""

struct Dimensions
    # Pond information and dimensions
    name::String
    # maximum depth (m)
    z0::Real
    # area (m²)
    A0::Real
    # capacity (m³)
    vol0::Real
end

mutable struct Setpoints
    # The pond volume after transferring its mixture (m³)
    post_transfer::Real
    # The pond volume after receiving the mixture from the upstream pond.
    received::Real
    # The volume to dilute obtained from μ. This can be > or < the pond's capacity (vol0) (m³)
    post_dilution::Real
    # The target transferring Q. For instance, the drum filters cannot support Q > 0.47 (m³/s)
    Q_target::Real
end

mutable struct Biology
    # Algae growth rate (1/day)
    μ::Float64
    # (kg)
    biomass::Float64
    # Algae density (kg/m³)
    ρ::Float64
    # Density after two fluids with different density equilibrate (kg/m³)
    ρ_post_transfer::Float64
end

mutable struct Pond
    # Pond attributes derived from the above structures
    dim::Dimensions
    set::Setpoints
    bio::Biology
    # The fluid height we cannot transfer (m)
    empty::Real 
    # Current depth (m) 
    z::Real
    # Volume of fluid currently in pond
    vol::Real
    # Transferring flow rate (m³/s)
    Q::Real
    # Dilution flow rate (m³/s)
    Qd::Real
    # Cumulative dilution (m³)
    diluted::Real
end

"""
Type of sluice gates used_ponds
"""

# Standard Weir equation
struct Weir
    name::String
    # Sluice gate width (m)
    B::Float64
end

# Only valid for pond equalisation
struct VerticalGate
    name::String
    # Sluice gate width (m)
    B::Float64
end

# Variable gate openness
mutable struct SluiceGate
    name::String
    # Sluice gate width (m)
    B::Real
    # Gate openness (m)
    a::Float64
end

"""
Pond network structures
"""

mutable struct Connection{T}
    # Connection name (e.g. Pond1__Pond2)
    name::String
    # Source pond (e.g. Pond1)
    source::Pond
    # Sink pond (e.g. Pond2)
    sink::Pond
    # Gate type (e.g. Weir)
    type::T
    # The connection state (e.g. T: transferring (open), G: growing (closed))
    state::Char
end

struct Network 
    ponds::Vector{Pond}
    # Given the pond string it returns the pond structure
    pond_lookup::Dict{String, Pond}
    # Account all the pond network connections
    connections::Vector{Connection}
    # Total number of connections
    N::Dict{String, Int64}
end

#|||||||||||||||||||||||||||||||||||||| METHODS |||||||||||||||||||||||||||||||||||||||

# Creates the pond network from a configuratoin provided in the 'inputs_path' spreadsheet
function setupPonds(n::Network, initial_conditions_path::String, inputs_path::String)
    df = DataFrame(XLSX.readtable(inputs_path, "Sheet1"))
    columns = size(df)[2]
    range = 3:columns
    N_row = 1
    depth_row = 5
    area_row = 6
    volume_row = 7
    B = Dict()
    Qd = Dict()
    overflow = Bool(df[27,3])
    # Initialise structures for the JSON pond-configuration
    ponds = []
    # Read pond dimensions and variables from a previous simulation (useful when doing more than 1 cycle)
    state_df = DataFrame(CSV.File(initial_conditions_path))
    used_ponds = names(state_df)
    # Assemble pond network
    for i in range
        # We read the pond dimensions from ponds_df 
        layer = filter(x -> !isspace(x), names(df)[i])
        z0 = df[depth_row, i]
        area = df[area_row, i]
        vol0 = df[volume_row, i]
        N_ponds = df[N_row, i]
        n.N[layer] = N_ponds
        μ = df[9,i]
        ρ = df[10,i]
        vol_t0 = df[11,i]
        empty = df[12,i]
        # We read the model parameters and variables from state_df and inputs
        post_transfer = empty*vol_t0
        received = df[16,i]
        post_dilution = df[17,i]
        # Initial transferring flow rate (m³/s)
        Q0 = 0.0
        # Initial dilution flow rate (m³/s)
        Qd0 = 0.0
        # Assemble pond network for the case where the pond has only one connection
        if (N_ponds > 1)
            for j in 1:N_ponds
                pond_name = @sprintf("%s_%d", layer, j)
                B[pond_name] = df[8,i]
                # Use the Q-max-transf specified by the user only for the last level ponds
                # The remaining ponds use a Q-max-transf equal to the one obtain when the
                # gates are fully oppened
                Q_target = df[13,i]
                # if occursin("Outdoor5", layer)
                #     Q_target = df[13,i]
                # else
                #     Q_target = (1.705*B[layer]) * z0^(3/2)
                # end
                Qd[pond_name] = df[14,i]
                if pond_name in used_ponds
                    dim = Dimensions(pond_name, z0, area, vol0)
                    set = Setpoints(post_transfer, received, post_dilution, Q_target)
                    bio = Biology(μ, 0.0, ρ, 0.0)
                    # Initialise variables with the previous simulation states
                    vol = 0.0
                    z= 0.0
                    vol = state_df[end, pond_name]
                    z = vol/area
                    # Note that the diluted volume is initialised using the recived volume
                    p = Pond(dim, set, bio, empty, z, vol, Q0, Qd0, received)
                    push!(n.ponds, p)
                    n.pond_lookup[dim.name] = p
                    # Create harvesters to account for the harvested volume and thus, yield
                    # I can only do this if the firts pond in the UI is the last level pond
                    if i == 3
                        for k in 1:Int(N_ponds/2)
                            dim = Dimensions(@sprintf("%s_%d", "harvester", k), 1, 2*12000.0, 2*12000.0)
                            set = Setpoints(0.0, 0.0, 0.0, 0.0)
                            bio = Biology(0.0, 0.0, 0.0, 0.0)
                            h = Pond(dim, set, bio, empty, 3, 2*12000, 0.0, 0.0, 0.0)
                            n.pond_lookup[@sprintf("%s_%d", "harvester", k)] = h
                        end
                    end
                end
            end
        else
            # Assemble pond network for the case where the pond has more than one connection
            if layer in used_ponds
                B[layer] = df[8,i]
                # Use the Q-max-transf specified by the user only for the last level ponds
                # The remaining ponds use a Q-max-transf equal to the one obtain when the
                # gates are fully oppened
                Q_target = df[13,i]
                # if occursin("Outdoor5", layer)
                #     Q_target = df[13,i]
                # else
                #     Q_target = (1.705*B[layer]) * z0^(3/2)
                # end
                Qd[layer] = df[14,i]
                dim = Dimensions(layer, z0, area, vol0)
                set = Setpoints(post_transfer, received, post_dilution, Q_target)
                bio = Biology(μ, 0.0, ρ, 0.0)
                # Initialise variables with the previous simulation states
                vol = 0.0
                z = 0.0
                vol = state_df[end, layer]
                z = vol/area
                p = Pond(dim, set, bio, empty, z, vol, Q0, Qd0, received)
                push!(n.ponds, p)
                n.pond_lookup[dim.name] = p
            end
        end
        # If no harvested pond was created
        if "harvester" ∉ keys(n.pond_lookup)
            # Create harvester pond to account for the harvested volume and thus, yield
            dim = Dimensions("harvester", 1, 2*12000.0, 2*12000.0)
            set = Setpoints(0.0, 0.0, 0.0, 0.0)
            bio = Biology(0.0, 0.0, 0.0, 0.0)
            h = Pond(dim, set, bio, empty, 3, 0.0, 0.0, 0.0, 0.0)
            n.pond_lookup["harvester"] = h
        end
        # Assemble pond-dimensions dictionary for the JSON format (used in the fornt-end)
        if !occursin("G", layer)
            dponds = OrderedDict()
            dponds["name"] = layer
            dponds["volume"] = vol0
            dponds["length"] = df[3,i]
            dponds["width"] = df[4,i]
            dponds["count"] = N_ponds
            push!(ponds, dponds)
        end
    end
    return B, Qd, overflow, ponds
end

# reads the connections from a network csv file (e.g. pond-network.csv)
# and creates `Connection` objects to represent them
# note that this depends on being able to lookup the individual pond objects, 
# by name, in the Network.pond_lookup dictionary
function setupConnections(file::String, n::Network, B::Dict, strain::String)
    for row in CSV.File(file, header=false)
        source = row[1]
        sink = row[2]
        type = row[3]
        name = @sprintf("%s__%s", source, sink)

        # Create Sluice Gate object
        if type == "weir"
            gate = Weir("Weir", B[source])
        elseif type == "adjacent"
            gate = VerticalGate("Vertical Gate", 1)
        elseif type == "sluicegate"
            # Initialise with all gates closed
            gate = SluiceGate("Sluice Gate", B[source], 0.0)
        else
            println("unknown gate type: "*gate)
        end
        source_pond = n.pond_lookup[source]

        # The following calculations are based on a specific configuration provided by the Science team.
        # The setpoint initialisations depend on the pond configuration and the particular way the Science
        # and Engineering solve the problem or design the system. 
        if strain == "Duna"
        upstream = n.pond_lookup["Outdoor4_1"]
        received = upstream.dim.vol0 - upstream.dim.vol0*source_pond.empty
            # Cluster 1
            if source in ["Outdoor5_1","Outdoor5_2"]
                source_pond.set.received = 0.0
                source_pond.diluted = 0.0
            # Cluster 2
            elseif source in ["Outdoor5_3","Outdoor5_4"]
                received_cluster1 = received*0.189
                # Received: Cluster1 + Cluster2
                source_pond.set.received = (received*0.283) + received_cluster1
                source_pond.diluted = (received*0.283) + received_cluster1
                source_pond.set.post_dilution = source_pond.set.received*2^(source_pond.bio.μ/log(2))
            # Cluster 3
            elseif source in ["Outdoor5_5","Outdoor5_6"]
                source_pond.set.received = received*0.528
                source_pond.diluted = received*0.528
                source_pond.set.post_dilution = source_pond.set.received*2^(source_pond.bio.μ/log(2))
            end
        end
        sink_pond = n.pond_lookup[sink]
        c = Connection(name, source_pond, sink_pond, gate, 'G')
        push!(n.connections, c)
    end
end

# Dictionary that contains the pond setpoint values
function getSetpoints(n::Network)
    d = Dict{String, Any}()
    for pond in n.ponds
        name = pond.dim.name
        d[name*"__capacity"] = pond.dim.vol0
        d[name*"__post-transfer"] = deepcopy(pond.set.post_transfer)
        d[name*"__post-dilution"] = deepcopy(pond.set.post_dilution)
    end
    return d
end

# Initialise state dictionary
function initialiseState(n::Network)
    d = Dict{String, Any}()
    for pond in n.ponds
        name = pond.dim.name
        d[name*"__volume"] = deepcopy(pond.vol)
        d[name*"__transferred"] = false
        d[name*"__diluted"] = deepcopy(pond.set.received)
    end
    d["bleeding"] = false
    # The pond network configuration using clusters is specific for the beta-carotene
    # Special case for the source bags
    d["bags__transferred"] = false
    d["day"] = 1
    d["Cluster1__filled"] = false
    d["Cluster2__filled"] = false
    d["Cluster3__filled"] = false
    # ! Hard coded: The following values must be derived from the Science and Engineering
    # calculations. For now they are hard coded to rapid prototype the network system 
    d["Cluster1__setpoint"] = 4410
    d["Cluster2__setpoint"] = 1738
    d["Cluster3__setpoint"] = 2*(9004.1*0.528) # (2 x 4754.16)
    d["Cluster1__equalised"] = false
    d["Cluster2__equalised"] = false
    d["Cluster3__equalised"] = false
    return d
end

function bleedingRequired(n::Network, state::Dict{String, Any}, set::Dict{String, Any}, strain::String)
    ponds_to_bleed = []

    if strain == "Duna"
        last_layer = 14
    else
        last_layer = length(n.N)
    end

    for c in n.connections[1:last_layer]
        name = c.source.dim.name
        p = c.source
        # If the diluted volume > pond's capacity plus 5%, then bleed
        if set[name*"__post-dilution"] > 1.05*set[name*"__capacity"] && state["day"] == 1
            push!(ponds_to_bleed, name)
        end
    end
    if isempty(ponds_to_bleed)
        return false
    else
        return true
    end
end

# Update the site variables at each timestep
function updateState(n::Network, state::Dict{String, Any}, set::Dict{String, Any}, strain::String, t::Int64)
    if strain == "Duna"
        # If statement that works as a togle switch to make sure the state is not evaluated again
        if state["Cluster1__filled"] state["Cluster1__filled"] = true else state["Cluster1__filled"] = rules.sidetransfer["Cluster1__filled"](state, set) end
        if state["Cluster2__filled"] state["Cluster2__filled"] = true else state["Cluster2__filled"] = rules.sidetransfer["Cluster2__filled"](state, set) end
        if state["Cluster3__filled"] state["Cluster3__filled"] = true else state["Cluster3__filled"] = rules.sidetransfer["Cluster3__filled"](state, set) end
        if state["Cluster1__equalised"] state["Cluster1__equalised"] = true else state["Cluster1__equalised"] = rules.sidetransfer["Cluster1__equalised"](state) end
        if state["Cluster2__equalised"] state["Cluster2__equalised"] = true else state["Cluster2__equalised"] = rules.sidetransfer["Cluster2__equalised"](state) end
        if state["Cluster3__equalised"] state["Cluster3__equalised"] = true else state["Cluster3__equalised"] = rules.sidetransfer["Cluster3__equalised"](state) end
    end

    # Transferring states
    for pond in n.ponds
        name = pond.dim.name
        state[name*"__volume"] = deepcopy(pond.vol)

        # If the pond's mixture have been transferred, then update the diluted state and the biomass
        # to account for the upcomming diluted volume
        if state[name*"__transferred"]
            state[name*"__diluted"] = deepcopy(pond.vol)
            continue
        else
            # Otherwise keep evaluating the transferring rules
            state[name*"__transferred"] = rules.transfer[name*"__transferred"](state, set)

            # Slide 20 Jun 2023
            if name ∉ getPondsNoSource(n)
                set[name*"__post-transfer"] = deepcopy(pond.set.post_transfer)
                set[name*"__post-dilution"] = deepcopy(pond.set.post_dilution)
                state[name*"__diluted"] = deepcopy(pond.diluted)
                # Biomass
                pond.bio.ρ_post_transfer = deepcopy(pond.bio.ρ)
                source = n.pond_lookup[getSource(n, pond.dim.name)]
                vol_post_transfer = (source.vol - source.set.post_transfer) + pond.vol
                pond.bio.biomass = pond.bio.ρ_post_transfer*vol_post_transfer
            end

            # If I am diluting a pond that has no source,
            # I have to update its diluted and biomass state
            if rules.dilute[name](state, set)
                state[name*"__diluted"] = deepcopy(pond.diluted)
                if name == "Outdoor5_1"
                    pond.bio.biomass = deepcopy(n.ponds[2].bio.biomass)
                    pond.bio.ρ_post_transfer = deepcopy(n.ponds[2].bio.ρ)
                end
            end
        end
    end
    # Bags rules
    if !state["bags__transferred"] && state[n.ponds[end].dim.name*"__transferred"]
        state["bags__transferred"] = n.ponds[end].vol <= n.ponds[end].set.received
    end

    # # Bleeding states
    if state["bleeding"] && state[n.ponds[1].dim.name*"__transferred"]
        return false
    else
        return true
    end
end

# Bleeding:
# When the ponds volume plus the diluted volume, calculated according to the algae growth rate,
# is greater than the pond's capacity plus 5%, then we have to bleed the pond. 
# We use the term "bleeding" to refer to the process of removing a fraction of the pond's mixture
# that allows us to dilute the pond with seawater without overflowing the pond.
function setupBleeding(n::Network, state::Dict{String, Any}, set::Dict{String, Any})
    # Only evaluate bleeding when the first pond has transferred
    if state[n.ponds[end].dim.name*"__transferred"] && !(state["day"] == 2)
        ponds_to_bleed = []
        # ! This will not work if we have a pond configuration with clusters
        for p in n.ponds
            name = p.dim.name
            # If the diluted volume > pond's capacity plus 5%, then bleed
            if set[name*"__post-dilution"] > 1.05*set[name*"__capacity"] && state["day"] == 1
                push!(ponds_to_bleed, name)
                p.set.post_transfer =  p.dim.vol0/2^(p.bio.μ/log(2))
                p.set.post_dilution = p.set.post_transfer*2^(p.bio.μ/log(2))
                state[name*"__transferred"] = false
            end
        end
        
        if ponds_to_bleed != []
            state["bleeding"] = true
            to_bleed = zeros(Real, length(ponds_to_bleed))

            # Compute the volumes to bled and Q per pond
            times = zeros(Real, length(ponds_to_bleed)+1)
            # Empty the first bleeding pond in 2.5 minutes (150 seconds)
            times[1] = 150

            # Define Q-bleeding: This needs to be reviewed in upcomming versions
            for i in eachindex(ponds_to_bleed)
                p = n.pond_lookup[ponds_to_bleed[i]]
                to_bleed[i] = p.vol - p.set.post_transfer
                suma = sum(to_bleed[1:i])
                p.set.Q_target = suma/times[i]
                times[i+1] = times[i] + 60
            end
        end
    end
end

# Update the ponds states, volumes and setpoints
function nextDay(n::Network, state::Dict{String, Any})
    state["Cluster1__equalised"] = false
    state["Cluster2__equalised"] = false
    state["Cluster3__equalised"] = false
    state["Cluster1__filled"] = false
    state["Cluster2__filled"] = false
    state["Cluster3__filled"] = false
    state["day"] = state["day"] + 1

    for pond in n.ponds
        name = pond.dim.name
        pond.set.received = deepcopy(pond.vol)
        # Start transferring by setting the `transferred` state to false
        state[name*"__transferred"] = false
        # ! Here, I have to implement the growth rate equation
        pond.bio.ρ = 0.032

        # The following logic is spefic fr the beta-carotene netwrok configuration
        # Even days
        if state["day"] in [2,4]
            # Outdoor4s always dilute up to their capacity on even days
            if occursin("Outdoor4", name)
                source = n.pond_lookup[getSource(n, name)]
                pond.set.received = deepcopy(pond.vol)
                pond.diluted = deepcopy(pond.vol)
                pond.set.post_dilution = deepcopy(pond.dim.vol0)
                state[name*"__transferred"] = true
            end
            # Outdoor5 ponds
            if occursin("Outdoor5", name)
                # Only update Cluster_setpoints once
                # Cluster 1:
                #            Force volumes to zero to simplify the calculations
                if name == "Outdoor5_1"
                    state[name*"__transferred"] = true
                    pond.vol = 0.0
                    pond.set.received = deepcopy(pond.vol)
                    pond.diluted = deepcopy(pond.vol)
                    # ! Hard coded: I have to manually use the volume of OD4_1, because OD5_1 doesn't have an upstream pond
                    o4 = n.ponds[7]
                    state["Cluster1__setpoint"] = 2*(o4.dim.vol0 - o4.set.post_transfer)*0.189*2^(pond.bio.μ/log(2))
                    pond.set.post_dilution = (state["Cluster1__setpoint"]/2)*2^(pond.bio.μ/log(2))
                elseif name == "Outdoor5_2"
                    pond.vol = 0.0
                    state[name*"__transferred"] = true
                    pond.set.received = deepcopy(pond.vol)
                    pond.diluted = deepcopy(pond.vol)
                    pond.set.post_dilution = (state["Cluster1__setpoint"]/2)*2^(pond.bio.μ/log(2))
                    # Cluster 2:
                    #           I have to update the diluted volume with the cluster vol after the side transfer
                elseif name == "Outdoor5_3"
                    upstream = n.pond_lookup[getSource(n, name)]
                    state["Cluster2__setpoint"] = 2*(upstream.dim.vol0 - upstream.set.post_transfer)*0.283*2^(pond.bio.μ/log(2))
                    pond.set.received = state["Cluster2__setpoint"]/2
                    pond.diluted = state["Cluster2__setpoint"]/2
                    pond.set.post_dilution = pond.set.received*2^(pond.bio.μ/log(2))
                elseif name == "Outdoor5_4"
                    pond.set.received = state["Cluster2__setpoint"]/2
                    pond.diluted = state["Cluster2__setpoint"]/2
                    pond.set.post_dilution = (state["Cluster2__setpoint"]/2)*2^(pond.bio.μ/log(2))
                    # Cluster 3
                    #           I have to update the diluted volume with the cluster vol after the side transfer
                elseif name == "Outdoor5_5"
                    upstream = n.pond_lookup[getSource(n, name)]
                    state["Cluster3__setpoint"] = 2*(upstream.dim.vol0 - upstream.set.post_transfer)*0.528*2^(pond.bio.μ/log(2))
                    pond.set.received = state["Cluster3__setpoint"]/2
                    pond.diluted = state["Cluster3__setpoint"]/2
                    pond.set.post_dilution = pond.set.received*2^(pond.bio.μ/log(2))
                elseif name == "Outdoor5_6"
                    pond.set.received = state["Cluster3__setpoint"]/2
                    pond.diluted = state["Cluster3__setpoint"]/2
                    pond.set.post_dilution = (state["Cluster3__setpoint"]/2)*2^(pond.bio.μ/log(2))
                end
            end
        end
    end
    return getSetpoints(n)
end

# Returns the edges of a particular pond and the ones that are open
function getEdges(n::Network, state::Dict{String, Any}, set::Dict{String, Any}, source::String)

    # Transfer or bleeding?
    if state["bleeding"]
        r = rules.bleed
    else
        r = rules.gate
    end

    # r = rules.gate
    sinks = String[]
    for c in n.connections
        if source == split(c.name, "__")[1]
            push!(sinks, split(c.name, "__")[2])
        end
    end
    open = []
    for sink in sinks
        push!(open, r[source*"__"*sink](state, set))
    end
    N_open = sum(open)
    return sinks, N_open
end

# Returns the names of the pond edges
function getEdges(n::Network, source::String)
    sinks = []
    for c in n.connections
        if source == split(c.name, "__")[1]
            push!(sinks, split(c.name, "__")[2])
        end
    end
    return sinks
end

# Returns the source pond
function getSource(n::Network, name::String)
    source = []
    for c in n.connections
        if occursin(name, c.name)
            if c.sink.dim.name == name
                push!(source, c.source.dim.name)
            end
        end
    end
    if size(source)[1] == 0
        return error("Pond "*name*" has no source")
    end
    # Ignore adjacent connections
    return source[1]
end

# Return the ponds that have no sources
function getPondsNoSource(n::Network)
    source = []
    no_source = []
    # Get all the sink ponds
    for c in n.connections
        push!(source, push!(source, split(c.name, "__")[2]))
    end
    for p in n.ponds
        name = p.dim.name
        if name ∉ source
            push!(no_source, name)
        end
    end

    return no_source
end

#|||||||||||||||||||||||||||||||||||||||||||||||||| TRANSFERRING FUNCTIONS ||||||||||||||||||||||||||||||||||||||||||||||||||

# The following trasferring equations are empirical and taken from the book:
# Hydraulics for Civil Engineer by Peter Wynn

function verticalGateTransfer(c::Connection, N_open::Int64)
    B = c.type.B
    # Δz: Head loss [m]
    Δz = abs(c.source.z - c.sink.z)
    head = max(c.source.z, c.sink.z)
    Q = B*head*sqrt(2*9.81*Δz)
    # if the "source" actually has less volume than the sink
    # then the Q needs to be reversed
    if c.source.vol < c.sink.vol
        Q = -Q
    end
    return N_open*Q
end

function sluiceGateTransfer(c::Connection, N_open::Int64, bleeding::Bool)
    B = c.type.B
    K = 0.61
    # Actuator dependant
    speed = 0.004 # [m/s]

    # ! Control not implemented:
    # Start with the gate closed and open it until Q target is reached
    if bleeding
        if c.type.a <= (c.source.set.Q_target/(K*B*sqrt(2*9.81))) && c.type.a < c.source.dim.z0
        c.type.a += speed
        end
    else
        # Start with the gate closed and open it until Q target is reached
        if c.type.a < c.source.dim.z0
            c.type.a += speed
        end
    end

    # ! Control not implemented:
    # Start with the gate closed and open it until Q target is reached
    # if c.type.a < c.source.dim.z0
    #     c.type.a += speed
    # end
    # if c.type.a <= (c.source.set.Q_target/(K*B*sqrt(2*9.81))) && c.type.a < c.source.dim.z0
    #     c.type.a += speed
    # end
    # The vena contracta euqation is only valid when the gate is submerged
    # in the fluid. Otherwise, we have to use the weir equation
    if c.type.a < c.source.z
        # Vena contracta euqation
        Q = K*B*c.type.a*sqrt(2*9.81*c.source.z)
    else
        # Weir equation
        Q = (1.705*B) * c.source.z^(3/2)
    end
    return N_open*Q
end

# The fluid overflows according to the weir equation
function localOverflow(c::Connection, N_connections::Int64)
    B = c.type.B
    head = abs(c.source.z - c.source.dim.z0)
    if head < 0.009
        head = 200*head
    end
    Q = (1.705*B) * head^(3/2)
    return N_connections*Q
end

# Update the transferred and received volumes according to N of open gates.
# If we are transferring to more than two ponds at the same time, update
# the source parameters only when the first sink has been updated
function localTransfer(c::Connection, N_connections::Int64, N_open::Int64, counts::Int64, Q::Real)
    if counts == N_connections
        if N_open == 1
            # Update source fields
            c.source.vol = c.source.vol - Q
            c.source.z = c.source.vol/c.source.dim.A0
            c.source.Q = Q
        end
        # Update sink fields
        vol_in = c.source.Q/N_open
        c.sink.z = (vol_in/c.sink.dim.A0) + c.sink.z
        c.sink.vol = c.sink.vol + vol_in
        c.sink.bio.ρ = (c.source.bio.ρ*c.source.vol + c.sink.bio.ρ*c.sink.vol)/(c.source.vol + c.sink.vol)
    else
        # Update source fields
        c.source.vol = c.source.vol - Q
        c.source.z = c.source.vol/c.source.dim.A0
        c.source.Q = Q
        # Update sink fields
        vol_in = c.source.Q/N_open
        c.sink.z = (vol_in/c.sink.dim.A0) + c.sink.z
        c.sink.vol = c.sink.vol + vol_in
        c.sink.bio.ρ = (c.source.bio.ρ*c.source.vol + c.sink.bio.ρ*c.sink.vol)/(c.source.vol + c.sink.vol)
    end
    # Check if the depth/volume reached a negative value for the give time-step/gate-width
    if c.source.vol < 0.0
        c.source.vol = deepcopy(c.source.set.post_transfer)
        c.source.z = c.source.set.post_transfer/c.source.dim.A0
        println("Negative volume when transferring: Too small time-step or too large gate-width in -> "*c.name)
    end
end

function transfer(n::Network, state::Dict{String, Any}, set::Dict{String, Any}, t::Int64)
    gates = ones(Bool, length(n.connections))
    sources = String[]
    i = 1

    # Transfer or bleeding?
    if state["bleeding"]
        r = rules.bleed
    else
        r = rules.gate
    end
    # r = rules.gate

    for c in n.connections
        if r[c.name](state, set)
            # Count the number of edges to update the ponds' parameters, as well as the N of open gates
            sinks, N_open = getEdges(n, state, set, c.source.dim.name)
            source_name = c.source.dim.name
            push!(sources, source_name)
            counts = count(==(source_name), sources)
            N_connections = length(sinks)

            # Calculate the volume transferred using the chosen gate mechanism
            if c.type.name == "Weir"
                Q = weirTransfer(c, N_open)
            elseif c.type.name == "Vertical Gate"
                Q = verticalGateTransfer(c, N_open)
            elseif c.type.name == "Sluice Gate"    
                Q = sluiceGateTransfer(c, N_open, state["bleeding"])
            end
            localTransfer(c, N_connections, N_open, counts, Q)
            if state["bleeding"]
                c.state = 'B'    
            else
                c.state = 'T'
            end
            # c.state = 'T'
            gates[i] = true
        else
            c.state = 'G'
            gates[i] = false
        end
        i += 1
    end
    # Special case for the inoculation bags
    G0 = n.ponds[end]
    bags__G0 = G0.vol <= G0.set.received && state[G0.dim.name*"__transferred"] && !state["bags__transferred"]
    if bags__G0
        G0.vol = G0.vol + 0.01              # ! Assuming a 0.01 [m3/s] filling rate
        G0.z = G0.vol/G0.dim.A0
    end
    return gates
end

#|||||||||||||||||||||||||||||||||||||||||||||||||| DILUTION FUNCTIONS ||||||||||||||||||||||||||||||||||||||||||||||||||

# Fubction that assigns more flowrate to bigger ponds
function getDilutionWeights(n::Network, state::Dict{String, Any}, set::Dict{String, Any}, strain::String)
    weights = Dict{String}{Float64}()
    open = ones(Bool, length(n.ponds))
    
    # Return dilution gates dictionary to prevent evaluating rules in the dilute function
    gates = Dict{String}{Bool}()
    ponds = String[]
    sum = 0
    i = 1

    for p in n.ponds
        r = rules.dilute
        name = p.dim.name
        r = rules.dilute

        if r[name](state, set)
            gates[name] = true
            open[i] = true
            push!(ponds, name)
            sum += p.dim.vol0
        else
            gates[name] = false
        end
        i =+ 1
    end

    # Get volume percentages
    for p in ponds
        pond = n.pond_lookup[p]
        weights[p] = pond.dim.vol0/sum
    end
    return weights, gates, open
end

function dilute(n::Network, state::Dict{String, Any}, set::Dict{String, Any}, Qmax::Float64, Qreal::Dict{Any, Any}, strain::String)
    i = 1
    weights, gates, open = getDilutionWeights(n, state, set, strain)
    
    # Address only Outdoor5 ponds
    for p in n.ponds
        name = p.dim.name
        pond = n.pond_lookup[name]

        if gates[name]
            Qd = Qmax*weights[name]
            # All dilution pipes supports: Q_real = (volume post transferring)/15 min
            if Qd > Qreal[name]
                pond.Qd = copy(Qreal[name])
            else
                pond.Qd = copy(Qd)
            end
            pond.diluted = pond.diluted + pond.Qd
            pond.vol = pond.vol + pond.Qd
            pond.z = pond.diluted/pond.dim.A0
            pond.bio.ρ = pond.bio.biomass/pond.vol
        else
            pond.Qd = 0.0
        end
        i += 1
    end

    return gates, open
end

#|||||||||||||||||||||||||||||||||||||||||||||||||| SAVE FUNCTIONS ||||||||||||||||||||||||||||||||||||||||||||||||||

function initResultVariables(time::Int64, n::Network)
    seconds_array = zeros(time)
    z_array = zeros(time)
    vol_array = zeros(time)
    Q_array = zeros(time)
    Qd_array = zeros(time)
    diluted_array = zeros(time)
    gate_array = ['G' for i in 1:time]
    oppening_array = zeros(time)
    d = Dict()

    for p in n.ponds
        name = p.dim.name
        d["Q_"*name] = Q_array
        # Allways save the following variables
        d["Depth_"*name] = z_array
        d["Vol_"*name] = vol_array
        d["Qd_"*name] = Qd_array
        d["Diluted_"*name] = diluted_array
        # Connection state
        sinks = getEdges(n, name)
        for sink in sinks
            d["Gate_"*name*"__"*sink] = gate_array
            d["Oppening_"*name*"__"*sink] = oppening_array
        end
    end
    d["Seconds"] = seconds_array
    d["Harvested [m3]"] = seconds_array
    return d
end
    
function saveResults(sec::Int64, n::Network, df::DataFrame, checkpoints::Array{Int64,1}, day::Int64)
    if day == 1
        t = sec
    else
        t = sec - checkpoints[day-1]
    end

    df[t, "Seconds"] = sec
    last_layer_pond = split(n.connections[end].source.dim.name, "_")[1]
    df[t, "Harvested [m3]"] = n.connections[end].source.Q*n.N[last_layer_pond]
    # Update transferring status
    for c in n.connections
        # Update source
        df[t, "Vol_"*c.source.dim.name] = deepcopy(c.source.vol)
        df[t, "Depth_"*c.source.dim.name] = c.source.vol/c.source.dim.A0
        df[t, "Oppening_"*c.name] = c.type.a
        if c.state == 'T'
            df[t, "Gate_"*c.name] = 'T'
        elseif c.state == 'B'
            df[t, "Gate_"*c.name] = 'B'
        end
            df[t, "Q_"*c.source.dim.name] = c.source.Q
    end
    # Update diluting status
    for p in n.ponds
        if p.Qd > 0.0
            df[t, "Qd_"*p.dim.name] = deepcopy(p.Qd)
            df[t, "Diluted_"*p.dim.name] = deepcopy(p.diluted)
        end
    end
    return df
end

function getSimulationSummary(df::DataFrame, n::Network, start_datetime::Dates.DateTime, day::Int64)
    ###################################################################
    # PRODUCTION
    #||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||
    total_vol_harvested = 0.0
    #JSON
    dprod = Dict{String, Real}()
    prod = []
    for c in n.connections
        name = c.sink.dim.name
        if occursin("harvester", name) && name ∉ keys(dprod)
            dprod[name] = c.sink.vol*c.source.bio.ρ_post_transfer
            total_vol_harvested += c.sink.vol
            # JSON format to show in the visualisation App
            prodjson = OrderedDict()
            prodjson["Harvester"] = name
            prodjson["Harvested volume [m³]"] = round(c.sink.vol, digits=2)
            prodjson["Biomass [kg]"] = round(c.sink.vol*c.source.bio.ρ_post_transfer, digits=2)
            push!(prod, prodjson)
        end
    end
    prodjson = OrderedDict()
    prodjson["Harvester"] = "Total"
    prodjson["Harvested volume [m³]"] = round(total_vol_harvested, digits=2)
    prodjson["Biomass [kg]"] = round(total_vol_harvested*n.ponds[2].bio.ρ_post_transfer, digits=2)
    push!(prod, prodjson)

    ###################################################################
    # RULES
    #||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||
    function getRules(x::Dict{String, Function})
        r = []
        for row in x
            d_rules = OrderedDict{String, Any}()
            rule_name = row[1]
            rule_expr = "rule"
            d_rules["varname"] = rule_name
            d_rules["body"] = rule_expr
            push!(r, d_rules)
        end
        return r
    end    
    drules = OrderedDict()
    drules["gate_rules"] = getRules(rules.gate)
    drules["transferred_rules"] = getRules(rules.transfer)
    drules["dilution_rules"] = getRules(rules.dilute)

    ###################################################################
    # DURATION
    #||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||
    function getTimes(n::Network, activity::Char, start_datetime::Dates.DateTime, day::Int64)
        if day > 1
            start_datetime = start_datetime + Dates.Day(day-1)
        end
        # Transferring times
        if activity == 'T'
            Ncols = length(n.connections)
            conns = fill("", Ncols)
            width = zeros(Real, Ncols)
            oppen = zeros(Real, Ncols)
            start_vector = zeros(Dates.DateTime, Ncols)
            end_vector = zeros(Dates.DateTime, Ncols)
            duration = zeros(Real, Ncols)

            c = n.connections
            for i in eachindex(n.connections)
                conns[i] = c[i].name
                width[i] = c[i].type.B
                oppen[i] = c[i].type.a
                start = findfirst(==(activity), df[:, "Gate_"*c[i].name])
                fin = findlast(==(activity), df[:, "Gate_"*c[i].name])

                if any([isnothing(start), isnothing(fin)])
                    start_vector[i] = Dates.DateTime(0000, 01, 01, 00, 00)
                    end_vector[i] = Dates.DateTime(0000, 01, 01, 00, 00)
                    duration[i] = 0.0
                else
                    start_vector[i] = start_datetime + Dates.Second(start)
                    end_vector[i] = start_datetime + Dates.Second(fin)
                    duration[i] = fin - start
                end
            end
            return conns, width, oppen, start_vector, end_vector, duration
        end
        # Bledding times
        if activity == 'B'
            Ncols = length(n.connections)
            conns = fill("", Ncols)
            width = zeros(Real, Ncols)
            oppen = zeros(Real, Ncols)
            start_vector = zeros(Dates.DateTime, Ncols)
            end_vector = zeros(Dates.DateTime, Ncols)
            duration = zeros(Real, Ncols)

            c = n.connections
            for i in eachindex(n.connections)
                conns[i] = c[i].name
                width[i] = c[i].type.B
                oppen[i] = c[i].type.a
                start = findfirst(==(activity), df[:, "Gate_"*c[i].name])
                fin = findlast(==(activity), df[:, "Gate_"*c[i].name])

                if any([isnothing(start), isnothing(fin)])
                    start_vector[i] = Dates.DateTime(0000, 01, 01, 00, 00)
                    end_vector[i] = Dates.DateTime(0000, 01, 01, 00, 00)
                    duration[i] = 0.0
                else
                    start_vector[i] = start_datetime + Dates.Second(start)
                    end_vector[i] = start_datetime + Dates.Second(fin)
                    duration[i] = fin - start
                end
            end
            return conns, width, oppen, start_vector, end_vector, duration
        end
        # Dilution times
        if activity == 'D'
            Ncols = length(n.ponds)

            ponds = []
            start_vector = []
            end_vector = []
            duration = []
            for p in n.ponds
                name = p.dim.name
                push!(ponds, name)
                start = findfirst(!=(0.0), df[:, "Qd_"*name])
                fin = findlast(!=(0.0), df[:, "Qd_"*name])
                if any([isnothing(start), isnothing(fin)])
                    push!(start_vector, 0.0)
                    push!(end_vector, 0.0)
                    push!(duration, 0.0)
                else
                    push!(start_vector, start_datetime + Dates.Second(start))
                    push!(end_vector, start_datetime + Dates.Second(fin))
                    push!(duration, fin - start)            
                end
            end
            return ponds, start_vector, end_vector, duration
        end
    end
    ###################################################################
    # VOLUMES with DURATION
    #||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||
    function getVolumes(n::Network, start_datetime::Dates.DateTime)
        if day > 1
            start_datetime = start_datetime + Dates.Day(day-1)
        end
        ponds = []
        activity = []
        start_vector = []
        end_vector = []
        duration = []

        # volumes
        start_vol = []
        end_vol =[]

        # Transferring volumes
        for c in n.connections
            name = c.source.dim.name
            start = findfirst(==('T'), df[:, "Gate_"*c.name])
            fin = findlast(==('T'), df[:, "Gate_"*c.name])
            if any([isnothing(start), isnothing(fin)])
                continue
            else
                push!(ponds, name)
                push!(activity, "T")
                push!(start_vector, start_datetime + Dates.Second(start))
                push!(end_vector, start_datetime + Dates.Second(fin))
                push!(duration, fin - start)
                # volumes
                push!(start_vol, df[start, "Vol_"*name])
                push!(end_vol, df[fin, "Vol_"*name])
            end
        end

        # Bleeding volumes
        for c in n.connections
            name = c.source.dim.name
            start = findfirst(==('B'), df[:, "Gate_"*c.name])
            fin = findlast(==('B'), df[:, "Gate_"*c.name])
            if any([isnothing(start), isnothing(fin)])
                continue
            else
                push!(ponds, name)
                push!(activity, "B")
                push!(start_vector, start_datetime + Dates.Second(start))
                push!(end_vector, start_datetime + Dates.Second(fin))
                push!(duration, fin - start)
                # volumes
                push!(start_vol, df[start, "Vol_"*name])
                push!(end_vol, df[fin, "Vol_"*name])
            end
        end

        # Dilution volumes
        for p in n.ponds
            name = p.dim.name

            start = findfirst(!=(0.0), df[:, "Qd_"*name])
            fin = findlast(!=(0.0), df[:, "Qd_"*name])
            if any([isnothing(start), isnothing(fin)])
                continue
            else
                push!(ponds, name)
                push!(activity, "D")
                push!(start_vector, start_datetime + Dates.Second(start))
                push!(end_vector, start_datetime + Dates.Second(fin))
                push!(duration, fin - start)
                # volumes
                push!(start_vol, df[start, "Vol_"*name])
                push!(end_vol, df[fin, "Vol_"*name])
            end
        end
        d = OrderedDict("Ponds" => ponds, "Activity" => activity, "Start" => start_vector, "End" => end_vector,
                        "Duration [min]" => duration./60, "Duration [h]" => duration./3600,
                        "Pre [m³]" => start_vol, "Post [m³]" => end_vol)
        
        return DataFrame(d)
    end

    # Transferring times
    conns, width, oppen, start_vector, end_vector, duration = getTimes(n, 'T', start_datetime, day)
    d = OrderedDict("Connections" => conns, "Gate Width [m]" => width, "Max Gate Oppen [m]" => oppen,
                    "Start" => start_vector, "End" => end_vector,
                    "Duration [s]" => duration, "Duration [min]" => duration./60, "Duration [h]" => duration./3600)
    transferring_df = DataFrame(d)

    # Bleeding times
    conns, width, oppen, start_vector, end_vector, duration = getTimes(n, 'T', start_datetime, day)
    d = OrderedDict("Connections" => conns, "Gate Width [m]" => width, "Max Gate Oppen [m]" => oppen,
                    "Start" => start_vector, "End" => end_vector,
                    "Duration [s]" => duration, "Duration [min]" => duration./60, "Duration [h]" => duration./3600)
    if !isempty(d) bleeding_df = DataFrame(d) else println("The system was not bled") end

    # Dilution times
    ponds, start_vector, end_vector, duration = getTimes(n, 'D', start_datetime, day)

    d = OrderedDict("Ponds" => ponds, "Start" => start_vector, "End" => end_vector,
                    "Duration [s]" => duration, "Duration [min]" => duration./60, "Duration [h]" => duration./3600)
    dilution_df = DataFrame(d)

    # Dilution vlumes
    dilution_volumes_df = getVolumes(n, start_datetime)

    # Return selected statistics
    return drules, prod, transferring_df, dilution_df, dilution_volumes_df
end

#||||||||||||||||||||||||||||||||| END MODULE |||||||||||||||||||||||||||||||||
end

# Potential code used in the future
# This is a very specific control for the Duna configuration
    # Only for the Duna configuration
    # if strain == "Duna"
    #     for p in n.ponds
    #         name = p.dim.name
    #         # ! The following logic is spefic for the beta-carotene netwrok configuration
    #         # Ignore if the pond is in a harvesting day
    #         if day == 1
    #             if name ∈ ["Outdoor5_1", "Outdoor5_2"]
    #                 gates[name] = false
    #                 open[i] = false
    #                 continue
    #             end
    #         elseif day == 3
    #             if name ∈ ["Outdoor5_3", "Outdoor5_4"]
    #                 gates[name] = false
    #                 open[i] = false
    #                 continue
    #             end
    #         elseif day == 4
    #             if name ∈ ["Outdoor5_5", "Outdoor5_6"]
    #                 gates[name] = false
    #                 open[i] = false
    #                 continue
    #         end
    #         # Get dilution rules
    #         r = rules.dilute
    #         if r[name](state, set)
    #             gates[name] = true
    #             open[i] = true
    #             push!(ponds, name)
    #             sum += p.dim.vol0
    #         else
    #             gates[name] = false
    #         end
    #         i =+ 1
    #     end
    # end