a = LOAD 'NYSE-2000-2001.tsv' USING PigStorage('\t') AS (exchange, stock_symbol, date, stock_price_open, stock_price_high, stock_price_low, stock_price_close, stock_volume, stock_price_adj_close);
first_day = FILTER a by (date == '2001-01-02');
last_day = FILTER a by (date == '2001-12-31');
together = JOIN first_day by stock_symbol, last_day by stock_symbol;
-- describe together
swing = foreach together generate first_day::stock_symbol as stock_symbol, first_day::stock_price_open as stock_price_open, last_day::stock_price_close as stock_price_close, last_day::stock_price_close - first_day::stock_price_open as year_swing;
by_swing = ORDER swing by year_swing DESC;
dump by_swing;