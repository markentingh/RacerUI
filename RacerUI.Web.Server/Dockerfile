# Build context = repo root:  docker build -f RacerUI.Web.Server/Dockerfile .

FROM node:20 AS client
WORKDIR /src/RacerUI.Web.Client
COPY RacerUI.Web.Client/package*.json ./
RUN npm ci
COPY RacerUI.Web.Client/ ./
RUN npm run build

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY AssettoTools/ AssettoTools/
COPY RacerUI.Web.Server/ RacerUI.Web.Server/
WORKDIR /src/RacerUI.Web.Server
RUN dotnet restore "RacerUI.csproj"
RUN dotnet publish "RacerUI.csproj" -c Release -o /app/publish

FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final
WORKDIR /app
COPY --from=build /app/publish .
COPY --from=client /src/RacerUI.Web.Client/dist ./client
EXPOSE 80
EXPOSE 443
ENTRYPOINT ["dotnet", "RacerUI.dll"]
