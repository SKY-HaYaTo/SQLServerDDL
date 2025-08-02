
-- 最終設計

-- データ型の見直し: 日本語の文字を格納する場合、マルチバイト文字を正確に扱えるようにVARCHARをNVARCHARに修正しました。また、長いテキストを格納するTEXT型は非推奨のため、NVARCHAR(MAX)に置き換えました。

-- 命名規則: orderはSQLの予約語であるため、テーブル名をsales_orderに変更しました。

-- 制約の追加: IDENTITYを指定する列は、データ型（INT）とPRIMARY KEY制約を明示的に指定しました。また、テーブル作成時にFOREIGN KEY制約も追加しています。

-- テーブル構造の正規化: productsテーブルからproduct_quantityを削除しました。商品の在庫数はinventoryテーブルで一元管理するのが正規化の観点から良い設計です。

--
-- 顧客(customer)テーブル:
-- 日本語文字に対応するため、データ型をNVARCHARに変更
-- 郵便番号のフィールド名を'customer_zip_code'に変更
--
CREATE TABLE customer (
    customer_id         NVARCHAR(50)  NOT NULL PRIMARY KEY,
    customer_name       NVARCHAR(50)  NOT NULL,
    customer_name_kana  NVARCHAR(50)  NOT NULL,
    customer_sex        CHAR(1)       NOT NULL,
    customer_birthday   DATE          NOT NULL,
    customer_zip_code   NVARCHAR(10)  NOT NULL, -- 郵便番号に特化した型に変更
    customer_prefecture NVARCHAR(20)  NOT NULL,
    customer_address    NVARCHAR(100) NOT NULL,
    customer_phone      NVARCHAR(50)  NOT NULL,
    customer_fax        NVARCHAR(50)  NULL, -- FAXは必須ではないのでNULLを許容
    customer_mail       NVARCHAR(50)  NOT NULL
);
GO

--
-- 受注(sales_order)テーブル:
-- 'order'は予約語のため、テーブル名を'sales_order'に変更
-- order_idにIDENTITYプロパティとPRIMARY KEY制約を追加
-- order_ship_numberは文字列として扱うため、NVARCHARに変更
-- order_remarksはTEXT型ではなくNVARCHAR(MAX)に変更
-- FOREIGN KEY制約を明示的に追加
--
CREATE TABLE sales_order (
    order_id            INT           IDENTITY(1,1) PRIMARY KEY,
    customer_id         NVARCHAR(50)  NOT NULL,
    order_status        NVARCHAR(20)  NOT NULL,
    order_ship_date     DATE          NULL, -- 出荷日は未定の場合があるのでNULLを許容
    order_ship_number   NVARCHAR(50)  NULL, -- 配送伝票番号は出荷時に登録するためNULLを許容
    order_postage       INT           NOT NULL,
    order_remarks       NVARCHAR(MAX) NULL,
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
);
GO

--
-- 商品(products)テーブル:
-- product_quantityをinventoryテーブルで管理するため、このテーブルから削除
-- product_detailのデータ型をNVARCHAR(MAX)に変更
-- 日本語文字に対応するため、データ型をNVARCHARに変更
--
CREATE TABLE products (
    product_id      NVARCHAR(50)  NOT NULL PRIMARY KEY,
    product_name    NVARCHAR(50)  NOT NULL, -- 商品名を追加
    product_price   INT           NOT NULL,
    product_category NVARCHAR(50)  NOT NULL,
    product_type    NVARCHAR(20)  NOT NULL,
    product_detail  NVARCHAR(MAX) NULL
);
GO


--
-- 受注明細(order_detail)テーブル:
-- order_detail_idにIDENTITYプロパティとPRIMARY KEY制約を追加
-- order_idのデータ型をsales_orderテーブルに合わせてINTに変更
-- products_idのtypoをproduct_idに修正
-- FOREIGN KEY制約を明示的に追加
--
CREATE TABLE order_detail (
    order_detail_id INT          IDENTITY(1,1) PRIMARY KEY,
    order_id        INT          NOT NULL,
    product_id      NVARCHAR(50) NOT NULL,
    order_price     INT          NOT NULL,
    order_quantity  INT          NOT NULL,
    FOREIGN KEY (order_id) REFERENCES sales_order(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
GO



--
-- 在庫(inventory)テーブル:
-- inventory_idにIDENTITYプロパティとPRIMARY KEY制約を追加
-- FOREIGN KEY制約を明示的に追加
--
CREATE TABLE inventory (
    inventory_id           INT          IDENTITY(1,1) PRIMARY KEY,
    product_id             NVARCHAR(50) NOT NULL,
    inventory_quantity     INT          NOT NULL,
    inventory_arrival_date DATE         NULL, -- 入荷日は未定の場合があるのでNULLを許容
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
GO
