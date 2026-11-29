# HAPIClient.jl

[![DOI](https://zenodo.org/badge/935193759.svg)](https://doi.org/10.5281/zenodo.15108960)

A Julia client for the Heliophysics Application Programmer's Interface (HAPI).

HAPIClient.jl makes it easy to access heliophysics data from HAPI-compliant servers. The package supports:

- Listing available HAPI servers (See [HAPI Server Browser](https://hapi-server.org/servers/))
- Browsing catalogs of datasets
- Retrieving parameter information
- Downloading time series data
- Integration with Julia's ecosystem (Unitful, [DimensionalData](https://github.com/rafaqz/DimensionalData.jl))

## Installation

```julia
using Pkg
Pkg.add("HAPIClient")
```

## Quick Start

```@example start
using HAPIClient
using Dates

start_time = DateTime(2001, 1, 1, 5, 0, 0)
end_time = DateTime(2001, 1, 1, 6, 0, 0)
data = getdata(CDAWeb["AC_H0_MFI"][["Magnitude", "BGSEc"]], start_time, end_time)
```

## Navigation

- [Usage](usage.md) - Detailed usage examples and tutorials
- [API Reference](api.md) - Complete API documentation
