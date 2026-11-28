"""
    get_data(server, dataset, parameters, tmin, tmax; format, mask = true, verbose = 0, kw...)

Get data and metadata from a HAPI `server` for the comma-separated `parameters` (`""` for all) of `dataset` within `[tmin, tmax]`.

- `format`: `"csv"` or `"json"`; defaults to the server's preferred format.
- `mask`: read values equal to a parameter's `fill` as `NaN`, so an `integer` parameter with a `fill` reads as `Float64`.
- `verbose`, `kw...`: passed to `HTTP.get`.
"""
function get_data(server, dataset, parameters, tmin, tmax; format = format(server), mask = true, verbose = 0, kw...)
    format == "binary" && error("Binary format not yet implemented")
    uri = data_url(server, dataset, parameters, tmin, tmax; format)
    verbose > 0 && @info "Getting data from $uri"
    info = @async get_parameters(server, dataset, parameters)
    response = _get(uri; verbose, kw...)
    meta = fetch(info)
    verbose > 0 && @info "Got $(length(meta["parameters"]) - 1) parameters"
    return _variables(response.body, meta, mask, server, dataset, uri)
end

"""URL of the request [`get_data`](@ref) sends"""
function data_url(server, dataset, parameters, tmin, tmax; format = format(server))
    query = Dict(
        "id" => dataset,
        "parameters" => parameters,
        "time.min" => HAPIDateTime(tmin),
        "time.max" => HAPIDateTime(tmax),
        "format" => format
    )
    return URI(URI(url(server, "data")); query)
end

"""
    read_data(source, info; mask = true) :: HAPIVariables

Parse a CSV or JSON response, given as a file path or bytes.
`info` is `hapi(server, dataset, parameters)` for the same request; it supplies the column types.
"""
read_data(path::AbstractString, info; mask = true) = _variables(read(path), info, mask, nothing, nothing, URI(abspath(path)))
read_data(body::AbstractVector{UInt8}, info; mask = true) = _variables(body, info, mask, nothing, nothing, URI())

# A JSON response starts with `{`, or `[` for servers sending the bare record array; a CSV record starts with its
# time. A time range without records is an empty CSV body, or a JSON status (code 1201) with no `data`, from CDAWeb.
function _variables(body, meta, mask, server, dataset, uri)
    params = meta["parameters"]
    data = isempty(body) ? [] :
        first(body) in (UInt8('{'), UInt8('[')) ? _checked(json_parse(body)) : read_csv(body, params)
    return HAPIVariables(data, params, meta, server, dataset, uri; mask)
end

_checked(json::AbstractDict) = (check_status_code(json); haskey(json, "data") ? json : [])
_checked(records) = records

"""
    get_data(path, tmin, tmax; kwargs...)

Get data and metadata using a `path` in the format "server/dataset/parameter".
"""
function get_data(path, tmin, tmax; kwargs...)
    # Split path into components - handle datasets with slashes
    parts = split(path, "/")
    length(parts) < 3 && throw(ArgumentError("Path must be in format 'server/dataset/parameter'"))

    # First part is server, last part is parameter, everything in between is dataset
    server = Server(parts[1])
    parameters = parts[end]
    dataset = join(parts[2:(end - 1)], "/")

    return get_data(server, dataset, parameters, tmin, tmax; kwargs...)
end

get_data(server, dataset, parameters, trange; kwargs...) = get_data(server, dataset, parameters, first(trange), last(trange); kwargs...)
get_data(path, trange; kwargs...) = get_data(path, first(trange), last(trange); kwargs...)
