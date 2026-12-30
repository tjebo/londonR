#' London postcodes, active and terminated
#'
#' Every postcode in the London region, with the areas it belongs to. Column
#' names carry the year of the geography (`lsoa11cd` is a 2011 LSOA, `lsoa21cd`
#' a 2021 one), and the boundaries from [london_boundaries()] use the same
#' names, so different years cannot be joined by accident.
#'
#' @format A data frame with one row per postcode:
#' \describe{
#'   \item{postcode}{Postcode, such as `"SW1A 1AA"`.}
#'   \item{active}{`TRUE` if in use, `FALSE` if terminated.}
#'   \item{terminated}{First day of the month of termination, `NA` if active.}
#'   \item{lad26cd}{Borough code.}
#'   \item{wd26cd, wd11cd}{Ward code, 2026 and 2011. 2011 wards are assigned
#'     through 2011 output areas; a few in the City of London span several wards
#'     and get the best fit. One Bromley postcode was outside London in 2011, so
#'     it has no `wd11cd`, and its other 2011 codes are not in London.}
#'   \item{msoa21cd, lsoa21cd, oa21cd}{2021 census area codes.}
#'   \item{msoa11cd, lsoa11cd}{2011 census area codes.}
#'   \item{lat, long}{Location in degrees (WGS84).}
#' }
#' [london_areas] explains the abbreviations.
#'
#' `attr(london_postcodes, "retrieved")` gives the download date.
#'
#' @source [Office for National Statistics (ONS) Postcode Directory](https://geoportal.statistics.gov.uk/search?q=PRD_ONSPD).
#'   Licence: [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
#'   Contains OS data (c) Crown copyright and database right. Contains Royal Mail
#'   data (c) Royal Mail copyright and database right. Contains National Statistics
#'   data (c) Crown copyright and database right.
"london_postcodes"

#' Made-up patients for examples
#'
#' Random active London postcodes with random outcomes. No real people.
#'
#' @format A data frame with columns `id`, `postcode`, `age` and `pcr`
#'   (`TRUE` for the event).
"example_patients"

#' Stations, bus stops, hospitals and GP practices in London
#'
#' Points for maps, as sf objects in WGS84 (EPSG:4326).
#'
#' `london_stations` has Tube, DLR, London Overground, Elizabeth line, tram and
#' other rail stations. Large interchanges appear once per network: Stratford has
#' separate Tube, DLR and rail entries.
#'
#' `london_bus_stops` has all active stops marked on the street, one row per stop,
#' so usually one for each direction.
#'
#' `london_hospitals` has NHS trust sites with inpatient services, as the trusts
#' report them for 2025/26. It has no private hospitals or outpatient clinics.
#' Names are as reported. `london_gps` has the main sites of active GP practices,
#' not their branches. Both are placed at the centre of their postcode.
#'
#' @format Columns:
#' \describe{
#'   \item{code}{Official code of the station, site or practice.}
#'   \item{name}{Name.}
#'   \item{modes}{Stations: `"tube"`, `"dlr"`, `"overground"`, `"elizabeth-line"`,
#'     `"tram"`, `"national-rail"`, separated by commas.}
#'   \item{lines}{Stations: Transport for London lines, separated by commas.}
#'   \item{trust}{Hospitals: NHS trust.}
#'   \item{type}{Hospitals: `"acute"`, `"specialist"`, `"community"`, `"mixed"`,
#'     `"mental_health"` or `"other_inpatient"`.}
#'   \item{stop}{Bus stops: letter or direction, such as `"Stop Q"` or `"->E"`.}
#'   \item{postcode}{Hospitals and practices: postcode.}
#'   \item{lad26cd, lsoa21cd}{Borough and LSOA code, see [london_areas]. Stations
#'     and bus stops have only the borough.}
#' }
#' The attribute `retrieved` gives the download date.
#' @seealso [add_nearest()] for the distance from postcodes to these places.
#' @source
#'   * Stations: [Powered by TfL Open Data](https://tfl.gov.uk/info-for/open-data-users/)
#'     and [Department for Transport NaPTAN data](https://naptan.dft.gov.uk)
#'   * Bus stops: [Department for Transport NaPTAN data](https://naptan.dft.gov.uk)
#'   * Hospitals: [NHS England Estates Returns Information Collection 2025/26](https://digital.nhs.uk/data-and-information/publications/statistical/estates-returns-information-collection)
#'   * GP practices: [NHS England Organisation Data Service](https://www.odsdatasearchandexport.nhs.uk)
#'
#'   Contains public sector information licensed under the
#'   [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
#'   Contains OS data (c) Crown copyright and database rights.
#' @examplesIf interactive()
#' library(ggplot2)
#' acute <- subset(london_hospitals, type == "acute")
#' ggplot() +
#'   basemap_london() +
#'   geom_sf(data = acute, colour = "red") +
#'   geom_sf_text(aes(label = name), data = acute, size = 2, vjust = -1)
#'
#' # Only Tube stations
#' tube <- london_stations[grepl("tube", london_stations$modes), ]
#' @name london_places
NULL

#' @rdname london_places
"london_stations"

#' @rdname london_places
"london_hospitals"

#' @rdname london_places
"london_gps"

#' @rdname london_places
"london_bus_stops"

#' Air quality in London
#'
#' Modelled average concentrations in 2022 for every LSOA of 2021, in micrograms
#' per cubic metre. Each value is the mean of all 20-metre grid cells in the LSOA,
#' not weighted by where people live. Levels next to busy roads are higher.
#'
#' For comparison, the World Health Organization recommended in 2021 that annual
#' averages stay below 10 for NO2, 5 for PM2.5 and 15 for PM10.
#'
#' @format A data frame with one row per LSOA:
#' \describe{
#'   \item{lsoa21cd}{LSOA code, see [london_areas].}
#'   \item{no2}{Nitrogen dioxide, mainly from traffic and heating.}
#'   \item{pm25, pm10}{Particles smaller than 2.5 and 10 micrometres.}
#' }
#' @source [London Atmospheric Emissions Inventory (LAEI) 2022](https://data.london.gov.uk/dataset/2lg5g)
#'   by the Greater London Authority and Transport for London. Licence: Open
#'   Government Licence.
#' @examplesIf interactive()
#' library(ggplot2)
#' ggplot(london_air_quality, aes(area_code = lsoa21cd, value = no2)) +
#'   geom_london(linewidth = 0)
"london_air_quality"

#' Public transport access in London
#'
#' How well each LSOA of 2011 was connected to public transport in 2015, as
#' calculated by Transport for London (TfL).
#'
#' The measure is an index without a unit, not a time or distance. For each place it
#' combines the walk to nearby stops and stations (bus stops within 8 minutes,
#' stations within 12) with the average wait, based on how often services
#' run on a weekday morning. More and closer services give a higher index. It does
#' not say where the services go, how fast or crowded they are, or whether they are
#' step-free. The Elizabeth line, opened in 2022, is not included.
#'
#' @format A data frame with one row per LSOA:
#' \describe{
#'   \item{lsoa11cd}{LSOA code of 2011, see [london_areas].}
#'   \item{ptai}{Public Transport Accessibility Index, average of the LSOA. Higher
#'     is better.}
#'   \item{ptal}{The same as a level (PTAL), from `0` and `1a` (worst) to `6b`
#'     (best), an ordered factor.}
#' }
#' @seealso [add_nearest()] for distances to stops and stations today.
#' @source [Transport for London Public Transport Accessibility Levels 2015](https://data.london.gov.uk/dataset/24rz6)
#'   on the London Datastore.
#' @examplesIf interactive()
#' library(ggplot2)
#' ggplot(london_transport_access, aes(area_code = lsoa11cd, value = ptal)) +
#'   geom_london(linewidth = 0)
"london_transport_access"

#' Crime in London
#'
#' `london_crime` has the crimes recorded in 12 months, November 2025 to October
#' 2026, for every LSOA and category. `london_homicides` has homicides for every
#' borough and year from 2003 to 2025. Both include the City of London, which has
#' its own police force.
#'
#' For a rate per 1,000 residents, use `1000 * n / residents`. Homicide rates are
#' usually given per 100,000 residents and year.
#'
#' @section Reading the rates:
#' * Residents are not the people at risk where many others work, shop or go out.
#'   This distorts central London, and above all the City of London: it has about
#'   8,600 residents, so its rates look extremely high.
#' * Residents are from the 2021 census for all years.
#' * Homicides are rare. Add up several years before you compare boroughs.
#' * Crimes are placed at a nearby street point to protect privacy, so some are in
#'   the wrong LSOA. About 0.4% have no location in London and are left out.
#' * Only crimes known to the police are counted.
#'
#' @format Data frames with these columns:
#' \describe{
#'   \item{lsoa21cd, lad26cd}{LSOA or borough code, see [london_areas].}
#'   \item{name}{Borough.}
#'   \item{category}{Type of crime, such as `"burglary"` or `"bicycle_theft"`. The
#'     categories are those of data.police.uk and add up to all crimes.
#'     `levels(london_crime$category)` lists them.}
#'   \item{year}{Calendar year in which the homicide was recorded.}
#'   \item{n}{Number of crimes or homicide victims, 0 if there were none. For the City of London,
#'     homicide offences.}
#'   \item{residents}{Residents in the 2021 census.}
#' }
#' 64 homicides that the Metropolitan Police did not assign to a borough are left
#' out.
#' @source
#'   * Crime: [data.police.uk](https://data.police.uk/data/)
#'   * Homicides: [Metropolitan Police homicide dashboard data](https://data.london.gov.uk/dataset/2l1w8)
#'   * Homicides in the City of London: [Home Office police recorded crime open data](https://www.gov.uk/government/statistical-data-sets/police-recorded-crime-and-outcomes-open-data-tables)
#'
#'   Licence: [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
#' @examples
#' # Average homicide rate per 100,000 residents and year, 2016 to 2025
#' recent <- subset(london_homicides, year >= 2016)
#' rate <- aggregate(n ~ lad26cd + name + residents, recent, sum)
#' rate$rate <- 1e5 * rate$n / 10 / rate$residents
#' head(rate[order(-rate$rate), ])
#' @examplesIf interactive()
#' library(ggplot2)
#' burglary <- subset(london_crime, category == "burglary")
#' ggplot(burglary, aes(area_code = lsoa21cd, value = 1000 * n / residents)) +
#'   geom_london(linewidth = 0)
#' @name london_crime
NULL

#' @rdname london_crime
"london_crime"

#' @rdname london_crime
"london_homicides"

#' Weather in London since 1948
#'
#' Monthly records of the Met Office station at Heathrow Airport, in the west of
#' London. Central London is often warmer, especially at night.
#'
#' **Not updated automatically:** the data end in November 2026 and only change with
#' a new version of londonR. Recent months are provisional and may be corrected
#' later.
#'
#' @format A data frame with one row per month:
#' \describe{
#'   \item{month}{First day of the month.}
#'   \item{temp_max, temp_min}{Average daily maximum and minimum in degrees Celsius.}
#'   \item{frost_days}{Days with air frost.}
#'   \item{rain_mm}{Total rain in millimetres.}
#'   \item{sun_hours}{Total hours of sunshine.}
#'   \item{provisional}{`TRUE` if the values may still change.}
#' }
#' Values are `NA` if the station did not report them.
#' @source [Met Office historic station data](https://www.metoffice.gov.uk/research/climate/maps-and-data/historic-station-data).
#'   Licence: [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
#' @examples
#' summer <- subset(london_weather, format(month, "%m") %in% c("06", "07", "08"))
#' year <- as.integer(format(summer$month, "%Y"))
#' tail(tapply(summer$temp_max, year, mean))
"london_weather"

#' Index of Multiple Deprivation for London
#'
#' The Index of Multiple Deprivation (IMD) combines measures of income, employment,
#' education, health, crime, housing and living environment for each Lower layer
#' Super Output Area (LSOA), a small census area, see [london_areas].
#'
#' There is one dataset for each index: 2025 (the newest), 2019 and 2015. The 2025
#' index uses LSOAs of 2021, the others LSOAs of 2011, and the code column is named
#' to match.
#'
#' Rank 1 and decile 1 are the most deprived. Ranks and deciles compare each
#' area with all of England, not only London. The scores of the parts have different
#' units, so compare parts by rank or decile. Scores and ranks of different years
#' cannot be compared directly.
#'
#' @format Data frames with one row per LSOA:
#' \describe{
#'   \item{lsoa21cd, lsoa11cd}{LSOA code: `lsoa21cd` in `london_imd_2025`, `lsoa11cd`
#'     in the earlier ones.}
#'   \item{imd_score, imd_rank, imd_decile}{The overall index.}
#'   \item{income_score, income_rank, income_decile}{Income deprivation.}
#'   \item{employment_score, employment_rank, employment_decile}{Employment deprivation.}
#'   \item{education_score, education_rank, education_decile}{Education, skills and training.}
#'   \item{health_score, health_rank, health_decile}{Health deprivation and disability.}
#'   \item{crime_score, crime_rank, crime_decile}{Crime.}
#'   \item{housing_score, housing_rank, housing_decile}{Barriers to housing and services.}
#'   \item{environment_score, environment_rank, environment_decile}{Living environment.}
#'   \item{child_income_score, child_income_rank, child_income_decile}{Children in income-deprived families (IDACI).}
#'   \item{older_income_score, older_income_rank, older_income_decile}{Income deprivation among older people (IDAOPI).}
#' }
#' @source
#'   * [English indices of deprivation 2025](https://www.gov.uk/government/statistics/english-indices-of-deprivation-2025)
#'   * [English indices of deprivation 2019](https://www.gov.uk/government/statistics/english-indices-of-deprivation-2019)
#'   * [English indices of deprivation 2015](https://www.gov.uk/government/statistics/english-indices-of-deprivation-2015)
#'
#'   Published by the Ministry of Housing, Communities and Local Government.
#'   Licence: [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
#' @examples
#' # Add the deprivation decile to patients
#' d <- add_geography(head(example_patients), postcode, to = "lsoa")
#' merge(d, london_imd_2025[c("lsoa21cd", "imd_decile")], all.x = TRUE)
#' @examplesIf interactive()
#' library(ggplot2)
#' ggplot(london_imd_2025, aes(area_code = lsoa21cd, value = health_decile)) +
#'   geom_london(linewidth = 0)
#' @name london_imd
NULL

#' @rdname london_imd
"london_imd_2025"

#' @rdname london_imd
"london_imd_2019"

#' @rdname london_imd
"london_imd_2015"

#' Travel times to hospitals and GPs in London
#'
#' Minutes from each LSOA of 2011 to the nearest general hospital and the nearest GP
#' practice in 2019, by public transport, bike, car and on foot. Calculated by the
#' Department for Transport for a Tuesday morning in October, between 7 and 10 am.
#'
#' @section What to know before using it:
#' * **Specialist hospitals are not included.** The list has only large general NHS
#'   hospitals. Eye, maternity, orthopaedic, heart and neurology hospitals were left
#'   out, so it differs from [london_hospitals].
#' * The nearest hospital may not be the one patients go to.
#' * Times are averages of the households in an LSOA, not of single postcodes.
#' * Public transport times include walking all the way where that is quicker.
#' * 5 minutes were added to every trip by car and bike for parking, and to trips by
#'   public transport for catching the first service. So for short trips, walking can
#'   look faster than driving.
#' * They are from before the Elizabeth line, which opened in 2022.
#' * 120 means 120 minutes or more.
#'
#' For newer times by public transport, and for any NHS hospital in London including
#' specialist ones, use [add_nearest()] with `by = "time"`.
#'
#' @format A data frame with one row per LSOA. All times are in minutes.
#' \describe{
#'   \item{lsoa11cd}{LSOA code of 2011, see [london_areas].}
#'   \item{hospital_public_transport, hospital_cycling, hospital_driving,
#'     hospital_walking}{To the nearest general hospital.}
#'   \item{gp_public_transport, gp_cycling, gp_driving, gp_walking}{To the nearest GP
#'     practice.}
#' }
#' @seealso [add_nearest()] for the distance or travel time from each postcode.
#' @source [Department for Transport journey time statistics](https://www.gov.uk/government/statistical-data-sets/journey-time-statistics-data-tables-jts),
#'   tables JTS0506 (hospitals) and JTS0505 (GPs).
#'   [Official notes and definitions](https://www.gov.uk/government/publications/journey-time-statistics-guidance/journey-time-statistics-notes-and-definitions-2019).
#'   Licence: [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
#' @examples
#' # Add the travel time to patients. It uses LSOAs of 2011.
#' d <- add_geography(head(example_patients), postcode, to = "lsoa", year = 2011)
#' merge(d, london_travel_times[c("lsoa11cd", "hospital_public_transport")], all.x = TRUE)
#' @examplesIf interactive()
#' library(ggplot2)
#' ggplot(london_travel_times, aes(area_code = lsoa11cd, value = hospital_public_transport)) +
#'   geom_london(linewidth = 0)
"london_travel_times"

#' Travel times to every hospital in London
#'
#' Minutes by public transport from every LSOA of 2021 to every hospital in
#' [london_hospitals], and to the GP practice in [london_gps] that is quickest to
#' reach. [add_nearest()] with `by = "time"` adds them to your data.
#'
#' @section How they were calculated:
#' * For Tuesday 12 January 2027, as the median of all departures between 8 and 9
#'   in the morning, with the [r5r](https://CRAN.R-project.org/package=r5r) package.
#' * Door to door: walking at 4.8 km per hour, waiting and changing are included.
#'   Where walking all the way is quicker, that is the time.
#' * With bus, Tube, DLR, tram, Overground, Elizabeth line and National Rail.
#' * From one postcode in each LSOA, its *middle postcode*, to the postcode of the
#'   hospital or practice. The middle postcode is the active postcode closest to the
#'   median latitude and median longitude of all active postcodes in the LSOA. It is
#'   therefore near most homes, unlike the geometric centre of the LSOA, which can be
#'   in a park. In a few LSOAs that postcode could not be connected to the street
#'   map, and the next closest was used.
#'
#' @section Limits:
#' * **They are for LSOAs, not postcodes.** In a test with 960 postcodes in 80 LSOAs,
#'   95% of trips took within 5 minutes of the time given for the LSOA, which is the
#'   time from its middle postcode. A few differed by about 20 minutes.
#' * **They are estimates.** They were compared with the
#'   [TfL journey planner](https://tfl.gov.uk/plan-a-journey/) for 59 random trips to
#'   acute and specialist hospitals: they were typically 2 minutes shorter, and 92%
#'   were within 10 minutes. The largest difference was 15 minutes.
#' * They follow the timetable. Delays, crowding, lifts and finding the way inside a
#'   station or hospital are not included, so real trips often take longer, and more
#'   so for people who walk slowly.
#' * Other times of day, and weekends, can be very different.
#' * **Not updated automatically:** they only change with a new version of londonR.
#'
#' @section Your own places, days and times:
#' londonR comes with a script that calculates times between any coordinates, on your
#' own computer. It needs Java and about 450 MB of downloads. Copy it to your project
#' and change the first part:
#'
#' `file.copy(system.file("scripts/travel_times.R", package = "londonR"), ".")`
#'
#' @section Comparison with a published study:
#' Verduzco Torres and McArthur (2024) calculated times between all LSOAs of Great
#' Britain, also with r5r, for a Tuesday morning in November 2021. For the 771,393
#' trips to London hospitals in both datasets, the median time was 69 minutes here and
#' 71 in the study. The correlation was 0.94, and 85% of trips were within 10 minutes.
#' For the acute hospital that is quickest to reach, 97% were.
#'
#' Differences are expected: the study is from before the Elizabeth line, and its trips
#' end at the centre of the LSOA of the hospital, not at the hospital. Use the study
#' for places outside London or other services, such as schools and supermarkets.
#'
#' @references
#' Verduzco Torres JR, McArthur DP (2024).
#' [Public transport accessibility indicators to urban and regional services in Great Britain](https://pmc.ncbi.nlm.nih.gov/articles/PMC10776568/).
#' *Scientific Data*, 11, 53. DOI 10.1038/s41597-023-02890-w.
#' [Data on Zenodo](https://zenodo.org/records/8037156).
#' @format Data frames with one row per trip:
#' \describe{
#'   \item{lsoa21cd}{LSOA code, see [london_areas].}
#'   \item{code}{Code of the hospital or practice, as in [london_hospitals] and
#'     [london_gps].}
#'   \item{minutes}{Travel time. Trips of more than 3 hours are left out.}
#' }
#' @source Calculated from:
#'   * [Department for Transport Bus Open Data](https://data.bus-data.dft.gov.uk),
#'     which includes Tube, DLR and tram. Powered by TfL Open Data. Licence:
#'     [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/)
#'   * [Electronic National Rail Timetable](https://www.networkrail.co.uk/industry-and-commercial/the-timetable/electronic-national-rail-timetable/),
#'     converted by [Planar Network](https://github.com/planarnetwork/gb-transit),
#'     from data of the Rail Delivery Group
#'   * [OpenStreetMap streets by Geofabrik](https://download.geofabrik.de/europe/united-kingdom/england/greater-london/index.html),
#'     (c) OpenStreetMap contributors, [Open Database Licence](https://www.openstreetmap.org/copyright)
#' @examples
#' # Typical time to each hospital, over all LSOAs
#' typical <- aggregate(minutes ~ code, london_hospital_times, median)
#' typical$name <- london_hospitals$name[match(typical$code, london_hospitals$code)]
#' head(typical[order(typical$minutes), ])
"london_hospital_times"

#' @rdname london_hospital_times
"london_gp_times"
