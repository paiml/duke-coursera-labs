# stage one builds with the full SDK, stage two keeps only the runtime and the built program
FROM mcr.microsoft.com/dotnet/sdk:10.0.405 AS build
WORKDIR /src
COPY webservice.csproj Program.cs ./
RUN dotnet publish -c Release -o /out

FROM mcr.microsoft.com/dotnet/aspnet:10.0.16
WORKDIR /app
# the framework logs only warnings, so the log shows the program's own lines
ENV Logging__LogLevel__Microsoft.AspNetCore=Warning
COPY --from=build /out .
USER app
EXPOSE 8080
ENTRYPOINT ["dotnet", "webservice.dll"]
