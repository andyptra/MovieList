# OMDb API — Example Documentation & Response

## Usage

All data requests are sent to the following endpoint:

```
https://www.omdbapi.com/?apikey=[yourkey]&
```

Request poster:

```
https://img.omdbapi.com/?apikey=[yourkey]&
```

---

## Parameters

| Parameter | Required  | Valid Options             | Default | Description                                                   |
|-----------|-----------|---------------------------|---------|---------------------------------------------------------------|
| `i`       | Optional* | IMDb ID (e.g., tt1285016) | empty   | A valid IMDb ID                                               |
| `t`       | Optional* | Movie title               | empty   | Movie title for search                                        |
| `type`    | No        | movie, series, episode    | empty   | Type of result to return                                      |
| `y`       | No        | (year)                    | empty   | Year of release                                               |
| `plot`    | No        | short, full               | short   | Plot summary length                                           |
| `r`       | No        | json, xml                 | json    | Data format                                                   |
| `callback`| No        | callback name             | empty   | JSONP callback name                                           |
| `v`       | No        | 1                         | 1       | API version (reserved)                                        |

> **Note:** At least one of the parameters `i` or `t` must be used.

---


## By Search

| Parameter  | Required | Valid options             | Default Value | Description                           |
|------------|----------|----------------------------|---------------|--------------------------------------|
| **s**      | Yes      |                            | `<empty>`      | Movie title to search for.          |
| type       | No       | movie, series, episode     | `<empty>`      | Type of result to return.           |
| y          | No       |                            | `<empty>`      | Year of release.                    |
| r          | No       | json, xml                  | json           | The data type to return.            |
| page       | No       | 1-100                      | 1              | Page number to return.              |
| callback   | No       |                            | `<empty>`      | JSONP callback name.                |
| v          | No       |                            | 1              | API version (reserved for future).  |


## Example Response (JSON)

```json
{
  "Title": "Star Wars: Episode IV - A New Hope",
  "Year": "1977",
  "Rated": "PG",
  "Released": "25 May 1977",
  "Runtime": "121 min",
  "Genre": "Action, Adventure, Fantasy",
  "Director": "George Lucas",
  "Writer": "George Lucas",
  "Actors": "Mark Hamill, Harrison Ford, Carrie Fisher",
  "Plot": "Luke Skywalker joins forces with a Jedi Knight, a cocky pilot, a Wookiee and two droids to save the galaxy from the Empire's world-destroying battle station, while also attempting to rescue Princess Leia from the mysterious Darth ...",
  "Language": "English",
  "Country": "United States",
  "Awards": "Won 6 Oscars. 70 wins & 31 nominations total",
  "Poster": "https://m.media-amazon.com/images/M/MV5BOGUwMDk0Y2MtNjBlNi00NmRiLTk2MWYtMGMyMDlhYmI4ZDBjXkEyXkFqcGc@._V1_SX300.jpg",
  "Ratings": [
    { "Source": "Internet Movie Database", "Value": "8.6/10" },
    { "Source": "Rotten Tomatoes", "Value": "94%" },
    { "Source": "Metacritic", "Value": "90/100" }
  ],
  "Metascore": "90",
  "imdbRating": "8.6",
  "imdbVotes": "1,526,669",
  "imdbID": "tt0076759",
  "Type": "movie",
  "DVD": "N/A",
  "BoxOffice": "$460,998,507",
  "Production": "N/A",
  "Website": "N/A",
  "Response": "True"
}
```
