
/*
    Project: Jessy - Online Pet Shop
    Database: JessyPetShop
    DBMS: Microsoft SQL Server
*/

IF DB_ID(N'JessyPetShop') IS NULL
BEGIN
    CREATE DATABASE JessyPetShop;
    PRINT 'Database JessyPetShop created successfully.';
END
ELSE
BEGIN
    PRINT 'Database JessyPetShop already exists.';
END;
GO
