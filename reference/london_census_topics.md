# Census topics

This only lists the topics. **To get the data, use
[`london_census()`](https://tjebo.github.io/londonR/reference/london_census.md)**
with a name from the column `topic`, such as
`london_census("unpaid_care")`.

## Usage

``` r
london_census_topics()
```

## Value

A data frame with the `topic`, the census table and a description.

## See also

[`london_census()`](https://tjebo.github.io/londonR/reference/london_census.md)
to get the data.

## Examples

``` r
london_census_topics()
#>                    topic  table                          description
#> 1                    age TS007A               Age in five-year bands
#> 2                    sex  TS008                                  Sex
#> 3              ethnicity  TS021                         Ethnic group
#> 4          birth_country  TS004                     Country of birth
#> 5               religion  TS030                             Religion
#> 6                english  TS029               Proficiency in English
#> 7                 health  TS037                       General health
#> 8             disability  TS038                           Disability
#> 9            unpaid_care  TS039             Provision of unpaid care
#> 10        household_type  TS003                Household composition
#> 11                tenure  TS054                               Tenure
#> 12          housing_type  TS044                   Accommodation type
#> 13          overcrowding  TS052        Occupancy rating for bedrooms
#> 14                  cars  TS045              Car or van availability
#> 15                  work  TS066                    Economic activity
#> 16            occupation  TS063                           Occupation
#> 17        travel_to_work  TS061        Method used to travel to work
#> 18        qualifications  TS067       Highest level of qualification
#> 19 household_deprivation  TS011 Households by deprivation dimensions

# Get the data for one of them
if (FALSE) { # interactive()
london_census("unpaid_care", area = "borough")
}
```
