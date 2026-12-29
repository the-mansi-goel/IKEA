-- check row counts after import

select count(*) as rows_2009_2010 from dbo.[year 2009-2010];
select count(*) as rows_2009_2010 from dbo.[year 2010-2011];

-- SQLQuery11 original: dbo.RetailCombined already exists; do not rerun SELECT INTO.
-- The 2010-2011 source is labelled 2009-2010 in the original SourceSheet value.
-- combine both years and convert types safely
select Invoice, StockCode, Description, Quantity,

	coalesce(
		try_convert(datetime2, invoicedate, 120),
		try_convert(datetime2, invoicedate, 105)
		)as InvoiceDate,

		try_convert(decimal(10, 2), price)as Price,
		Customer_ID, Country, '2009-2010' as SourceSheet

into dbo.RetailCombined
from dbo.[year 2009-2010]

union all -- 纵向合并，保留重复记录，排列到一起 | union = 合并 + 自动去重

select Invoice, StockCode, Description, Quantity,

	coalesce(
		try_convert(datetime2, invoicedate, 120),
		try_convert(datetime2, invoicedate, 105)
		)as InvoiceDate,

		try_convert(decimal(10, 2), price)as Price,
		Customer_ID, Country, '2010-2011' as SourceSheet

from dbo.[year 2010-2011]

-- confirm the conversion worked cleanly
select count(*) as total_rows from dbo.RetailCombined;
select count(*) as failed_dates from dbo.RetailCombined where InvoiceDate is null;
select count(*) as failed_prices from dbo.RetailCombined where Price is null;

-- check 1: missing customer id
select count(*) as missing_customerID
from dbo.RetailCombined where customer_id is null;

-- check 2:  negative or zero quantity
select count(*) as negative_quan
from dbo.RetailCombined where quantity <= 0;

-- check 3: missing description
select count(*) as missing_description
from dbo.RetailCombined where description is null;

-- check 4: exact duplicate rows
select invoice, stockcode, description, quantity, invoicedate, price, customer_id, country, 
	count(*) as exactDupeCount
from dbo.retailcombined
group by invoice, stockcode, description, quantity, invoicedate, price, customer_id, country
having count(*) > 1;

-- deduplicate and produce the final cleaned table
with deduped as (
	select *,
		ROW_NUMBER() over (
			partition by invoice, stockcode, description, quantity, invoicedate, price, customer_id, country
			order by (select null)
		)as RowNum
	from dbo.RetailCombined
)

select *
into dbo.RetailCleaned
from deduped
where RowNum = 1