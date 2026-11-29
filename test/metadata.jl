@testitem "Servers" begin
    servers = hapi()
    @test "https://cdaweb.gsfc.nasa.gov/hapi" in servers
    @test length(servers) > 0

    @test HAPIClient.get_capabilities(CDAWeb)["status"]["code"] == 1200
end

@testitem "Parameters" begin
    meta = hapi(CDAWeb, "AC_H0_MFI")
    @test HAPIClient.parameters(meta["parameters"])[1].name == "Time"

    # Requested parameters come with the time column first
    meta = hapi(CDAWeb, "AC_H0_MFI", "Magnitude,BGSEc")
    @test [p["name"] for p in meta["parameters"]] == ["Time", "Magnitude", "BGSEc"]
end
