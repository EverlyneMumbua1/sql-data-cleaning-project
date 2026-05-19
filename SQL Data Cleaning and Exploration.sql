-- Data_Cleaning 
;

select *
from layoffs;

create table layoffs_Staging
Like layoffs;

select *
from layoffs_Staging;

insert layoffs_Staging
select *
from layoffs;

-- Remove Duplicates ----__
;

select *, 
row_number () over (partition by company, location, industry, total_laid_off,
 percentage_laid_off, `date`,stage, country, funds_raised_millions) as row_num
from layoffs_Staging;


with duplicates_cte as
(select *, 
row_number () over (partition by company, location, industry, total_laid_off, percentage_laid_off, `date`,stage, country, funds_raised_millions) as row_num
from layoffs_Staging)
select *
from duplicates_cte
where row_num > 1; 


select *
from layoffs_Staging
where company = 'cazoo';



CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


select *
from layoffs_staging2
;

insert into layoffs_staging2
select *, 
row_number () over (partition by company, location, industry, total_laid_off,
 percentage_laid_off, `date`,stage, country, funds_raised_millions) as row_num
from layoffs_Staging;


delete 
from layoffs_staging2
where row_num > 1;

select *
from layoffs_Staging2
where company = 'cazoo';


select *
from layoffs_Staging2;

select company, trim(company)
from layoffs_Staging2;

update layoffs_Staging2
set company = trim(company);


Select Distinct (industry)
from layoffs_Staging2
order by 1;


Select *
from layoffs_Staging2
where industry like 'crypto%';


update layoffs_Staging2
set industry = 'Crypto'
where industry like 'crypto%';


select distinct location
from layoffs_Staging2
order by 1;

select distinct country
from layoffs_Staging2
order by 1;

select distinct country, trim(trailing '.' from country)
from layoffs_Staging2
order by 1;

update layoffs_Staging2
set country = 'United States'
where country like 'United States%';



select `date`,
str_to_date(date, '%m/%d/%Y') 
from layoffs_staging2;

update layoffs_staging2
set `date` = str_to_date(date, '%m/%d/%Y') ;

select `date`
from layoffs_Staging2;

alter table layoffs_Staging2
modify column `date` DATE;

-- Remove Nulls and Blanks

select *
from layoffs_Staging2
where total_laid_off is null
and percentage_laid_off is null;


select *
from layoffs_Staging2
where industry is null
or industry = '';

select *
from layoffs_Staging2
where company = 'airbnb';

update  layoffs_Staging2
set industry = null
where industry = '';

select t1.company, t1.location, t1.industry,t2.industry
from layoffs_Staging2 t1
join layoffs_Staging2 t2
	on t1.company = t2.company
where t1.industry is null 
and t2.industry is not null;

update layoffs_Staging2 t1
join layoffs_Staging2 t2
	on t1.company = t2.company
set t1.industry = t2.industry
where t1.industry is null 
and t2.industry is not null;

select *
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

delete
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

alter table layoffs_staging2
drop column row_num;

-- explore the data

select *
from layoffs_staging2;                                                                          

select max(total_laid_off), max(percentage_laid_off)
from layoffs_staging2; 

select *
from layoffs_staging2
where percentage_laid_off = 1
order by total_laid_off desc;

select *
from layoffs_staging2
where percentage_laid_off = 1
order by funds_raised_millions desc;

select company, sum(total_laid_off)
from layoffs_staging2
group by company
order by 2 desc;

select min(`date`), max(`date`)
from layoffs_staging2;

select industry, sum(total_laid_off)
from layoffs_staging2
group by industry
order by 2 desc;

select country, sum(total_laid_off)
from layoffs_staging2
group by country
order by 2 desc;

select year(`date`), sum(total_laid_off)
from layoffs_staging2
group by year(`date`)
order by 1;

select stage, sum(total_laid_off)
from layoffs_staging2
group by stage
order by 2 desc;

select substring(`date`, 1, 7) as `Year_Month`, sum(total_laid_off)
from layoffs_staging2 
where substring(`date`, 1, 7) is not null
group by `Year_Month`
order by 1 asc
;

with Rolling_Total as 
(select substring(`date`, 1, 7) as `Year_Month`, sum(total_laid_off) as Monthly_laid_off
from layoffs_staging2 
where substring(`date`, 1, 7) is not null
group by `Year_Month`
order by 1 asc)
select `Year_Month`, Monthly_laid_off, sum(Monthly_laid_off) over(order by `Year_Month`) as Rol_Total
from Rolling_Total
;


select company, year(`date`), sum(total_laid_off)
from layoffs_staging2
group by company, year(`date`)
order by 3 desc;

with Company_Year (Company, `Year`, Total_Layoffs) as
	(select company, year(`date`), sum(total_laid_off)
	from layoffs_staging2
	group by company, year(`date`)
	order by 3 desc), 
company_year_rank as 
	(select *, dense_rank () over(partition by `year` order by total_layoffs desc) as Ranking
	from Company_Year
	where `year` is not null)
select *
from company_year_rank
where Ranking <= 5;
















































































































































































































































































