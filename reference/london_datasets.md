# Datasets londonR knows about

Every dataset has a help page with its columns, source and limits. Open
it with the name in `get_with`, such as
[`?london_gps`](https://tjebo.github.io/londonR/reference/london_places.md)
or
[`?london_imd_2025`](https://tjebo.github.io/londonR/reference/london_imd.md).

## Usage

``` r
london_datasets()
```

## Value

A data frame with the function that returns each dataset, its year, code
column, licence and source.

## Examples

``` r
london_datasets()[, c("dataset", "year", "get_with")]
#>                                dataset year
#> 1                            postcodes   NA
#> 2                   borough boundaries 2026
#> 3                      ward boundaries 2026
#> 4                      ward boundaries 2011
#> 5                      lsoa boundaries 2021
#> 6                      lsoa boundaries 2011
#> 7                      msoa boundaries 2021
#> 8                      msoa boundaries 2011
#> 9        Index of Multiple Deprivation 2025
#> 10       Index of Multiple Deprivation 2019
#> 11       Index of Multiple Deprivation 2015
#> 12                         census: age 2021
#> 13                         census: sex 2021
#> 14                   census: ethnicity 2021
#> 15               census: birth_country 2021
#> 16                    census: religion 2021
#> 17                     census: english 2021
#> 18                      census: health 2021
#> 19                  census: disability 2021
#> 20                 census: unpaid_care 2021
#> 21              census: household_type 2021
#> 22                      census: tenure 2021
#> 23                census: housing_type 2021
#> 24                census: overcrowding 2021
#> 25                        census: cars 2021
#> 26                        census: work 2021
#> 27                  census: occupation 2021
#> 28              census: travel_to_work 2021
#> 29              census: qualifications 2021
#> 30       census: household_deprivation 2021
#> 31                            stations 2026
#> 32                       NHS hospitals 2026
#> 33                        GP practices 2026
#> 34                           bus stops 2026
#> 35                         air quality 2022
#> 36             public transport access 2015
#> 37   travel times to hospitals and GPs 2019
#> 38 public transport times to hospitals 2027
#> 39       public transport times to GPs 2027
#> 40                               crime 2026
#> 41                           homicides 2025
#> 42                             weather 2026
#>                                     get_with
#> 1                           london_postcodes
#> 2  london_boundaries("borough", year = 2026)
#> 3     london_boundaries("ward", year = 2026)
#> 4     london_boundaries("ward", year = 2011)
#> 5     london_boundaries("lsoa", year = 2021)
#> 6     london_boundaries("lsoa", year = 2011)
#> 7     london_boundaries("msoa", year = 2021)
#> 8     london_boundaries("msoa", year = 2011)
#> 9                            london_imd_2025
#> 10                           london_imd_2019
#> 11                           london_imd_2015
#> 12                      london_census("age")
#> 13                      london_census("sex")
#> 14                london_census("ethnicity")
#> 15            london_census("birth_country")
#> 16                 london_census("religion")
#> 17                  london_census("english")
#> 18                   london_census("health")
#> 19               london_census("disability")
#> 20              london_census("unpaid_care")
#> 21           london_census("household_type")
#> 22                   london_census("tenure")
#> 23             london_census("housing_type")
#> 24             london_census("overcrowding")
#> 25                     london_census("cars")
#> 26                     london_census("work")
#> 27               london_census("occupation")
#> 28           london_census("travel_to_work")
#> 29           london_census("qualifications")
#> 30    london_census("household_deprivation")
#> 31                           london_stations
#> 32                          london_hospitals
#> 33                                london_gps
#> 34                          london_bus_stops
#> 35                        london_air_quality
#> 36                   london_transport_access
#> 37                       london_travel_times
#> 38                     london_hospital_times
#> 39                           london_gp_times
#> 40                              london_crime
#> 41                          london_homicides
#> 42                            london_weather
```
