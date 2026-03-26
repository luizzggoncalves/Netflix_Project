# 🎬 Netflix Titles — SQL Analysis (PostgreSQL)

A personal SQL project using the Netflix titles dataset to practice and develop PostgreSQL skills, from basic queries to window functions and CTEs.

---

## 📁 Dataset

The dataset contains information about movies and TV shows available on Netflix, including title, type, director, cast, country, date added, release year, rating, duration, and genre.

| Column | Description |
|---|---|
| `show_id` | Unique identifier |
| `type` | Movie or TV Show |
| `title` | Title of the content |
| `director` | Director name |
| `casts` | Cast members |
| `country` | Country of origin |
| `date_added` | Date added to Netflix |
| `release_year` | Year of release |
| `rating` | Age rating |
| `duration` | Duration in minutes or seasons |
| `listed_in` | Genres |
| `description` | Brief description |

---

## 🗄️ Table Setup

```sql
DROP TABLE IF EXISTS netflix;
CREATE TABLE netflix (
    show_id      VARCHAR(6),
    type         VARCHAR(10),
    title        VARCHAR(250),
    director     VARCHAR(550),
    casts        VARCHAR(1050),
    country      VARCHAR(550),
    date_added   VARCHAR(55),
    release_year INT,
    rating       VARCHAR(15),
    duration     VARCHAR(15),
    listed_in    VARCHAR(250),
    description  VARCHAR(550)
);

COPY netflix
FROM '/path/to/netflix_titles.csv'
DELIMITER ','
CSV HEADER;
```

---

## 📝 Queries

### 🟢 Basic — SELECT, WHERE, ORDER BY, GROUP BY

**#01 — How many movies and TV shows are there?**
```sql
SELECT
    type,
    COUNT(*) AS count_type
FROM netflix
GROUP BY type;
```

**#02 — Which titles were released in 2020?**
```sql
SELECT
    title,
    type,
    release_year
FROM netflix
WHERE release_year = 2020
ORDER BY title;
```

**#03 — Top 10 directors with the most titles**
```sql
SELECT
    director,
    COUNT(*) AS title_count
FROM netflix
WHERE director IS NOT NULL
GROUP BY director
ORDER BY title_count DESC
LIMIT 10;
```

**#04 — Age ratings and how many titles each has**
```sql
SELECT
    rating,
    COUNT(*) AS title_count
FROM netflix
WHERE rating IS NOT NULL
GROUP BY rating
ORDER BY title_count DESC;
```

**#05 — Search titles by keyword ("love")**
```sql
SELECT
    title,
    type,
    release_year
FROM netflix
WHERE title ILIKE '%love%';
```

---

### 🟡 Intermediate — String functions, dates, subqueries

**#06 — In which month of the year are most titles added?**
```sql
SELECT
    EXTRACT(MONTH FROM TO_DATE(date_added, 'Month DD, YYYY')) AS month,
    COUNT(*) AS title_count
FROM netflix
WHERE date_added IS NOT NULL
GROUP BY 1
ORDER BY title_count DESC;
```

**#07 — Average movie duration by country**
```sql
SELECT
    country,
    AVG(duration_int) AS duration_avg,
    COUNT(*) AS title_count
FROM (
    SELECT
        country,
        CAST(SPLIT_PART(duration, ' ', 1) AS INTEGER) AS duration_int
    FROM netflix
    WHERE type = 'Movie'
        AND country IS NOT NULL
) AS subquery
GROUP BY country
HAVING COUNT(*) >= 5
ORDER BY duration_avg DESC;
```

**#08 — Countries with the greatest genre variety**
```sql
SELECT
    country,
    COUNT(DISTINCT genre) AS genre_count
FROM (
    SELECT
        country,
        UNNEST(STRING_TO_ARRAY(listed_in, ', ')) AS genre
    FROM netflix
    WHERE country IS NOT NULL
) AS subquery
GROUP BY country
ORDER BY genre_count DESC
LIMIT 10;
```

**#09 — Titles added in the last 30 days of the catalog**
```sql
SELECT
    title,
    TO_DATE(date_added, 'Month DD, YYYY') AS date_added
FROM netflix
WHERE TO_DATE(date_added, 'Month DD, YYYY') >= (
    SELECT MAX(TO_DATE(date_added, 'Month DD, YYYY'))
    FROM netflix
) - INTERVAL '30 days';
```

**#10 — Directors who made both movies and TV shows**
```sql
SELECT
    director,
    COUNT(DISTINCT type) AS type_count
FROM netflix
WHERE director IS NOT NULL
GROUP BY director
HAVING COUNT(DISTINCT type) = 2;
```

---

### 🔴 Advanced — CTEs, Window Functions, Arrays

**#11 — Country ranking by production over the years (top 3 per year)**
```sql
WITH production AS (
    SELECT
        country,
        release_year,
        COUNT(*) AS total
    FROM netflix
    WHERE country IS NOT NULL
    GROUP BY 1, 2
),
ranked AS (
    SELECT
        country,
        release_year,
        total,
        RANK() OVER (PARTITION BY release_year ORDER BY total DESC) AS rank
    FROM production
)
SELECT * FROM ranked
WHERE rank <= 3
ORDER BY release_year, rank;
```

---

## 💡 Key Concepts Practiced

- `GROUP BY`, `HAVING`, `ORDER BY`, `LIMIT`
- `ILIKE` for case-insensitive search
- `TO_DATE` and `EXTRACT` for date manipulation
- `SPLIT_PART` and `CAST` for string-to-number conversion
- `UNNEST` and `STRING_TO_ARRAY` for exploding multi-value fields
- Subqueries and CTEs (`WITH`)
- Window functions: `RANK()`, `PARTITION BY`, `LAG()`
- `GENERATE_SERIES` for gap detection

---

## 🛠️ Tools

- PostgreSQL 15+
- pgAdmin / DBeaver

---

## 📂 Dataset Source

[Netflix Movies and TV Shows — Kaggle](https://www.kaggle.com/datasets/shivamb/netflix-shows)
