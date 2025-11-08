
/*** 1) TẠO DATABASE ***/
IF DB_ID(N'ABCCompany') IS NOT NULL
BEGIN
    ALTER DATABASE ABCCompany SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ABCCompany;
END
GO
CREATE DATABASE ABCCompany;
GO
USE ABCCompany;
GO

/*** 2) TẠO BẢNG ***/
CREATE TABLE dbo.Department(
    DepartmentCode  VARCHAR(10)  NOT NULL PRIMARY KEY,
    DepartmentName  NVARCHAR(100) NULL
);
GO

CREATE TABLE dbo.Employee(
    EmployeeCode    VARCHAR(10)   NOT NULL PRIMARY KEY,
    EmployeeName    NVARCHAR(100) NOT NULL,
    DepartmentCode  VARCHAR(10)   NOT NULL
        CONSTRAINT FK_Employee_Department
        REFERENCES dbo.Department(DepartmentCode)
);
GO

CREATE TABLE dbo.Payroll(
    PayrollId               INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    EmployeeCode            VARCHAR(10) NOT NULL
        CONSTRAINT FK_Payroll_Employee
        REFERENCES dbo.Employee(EmployeeCode),
    PayrollMonth            DATE        NOT NULL,
    WorkingDays             INT         NOT NULL,
    DaysOffWithPay          INT         NOT NULL,
    DaysOffWithoutPay       INT         NOT NULL,
    BasicSalary             DECIMAL(18,2) NOT NULL,
    GrossSalary             DECIMAL(18,2) NOT NULL,
    NetSalary               DECIMAL(18,2) NOT NULL,
    Note                    NVARCHAR(200) NULL,
    CONSTRAINT UQ_Payroll_Employee_Month UNIQUE(EmployeeCode, PayrollMonth)
);
GO

/*** 3) CHÈN DỮ LIỆU ***/
/* Danh mục phòng ban */
INSERT INTO dbo.Department(DepartmentCode, DepartmentName) VALUES
('IT',   N'Information Technology'),
('HR',   N'Human Resources'),
('SALE', N'Sales');
GO

/* Danh mục nhân viên */
INSERT INTO dbo.Employee(EmployeeCode, EmployeeName, DepartmentCode) VALUES
('A1', N'Nguyễn Văn A', 'IT'),
('A2', N'Lê Thị Bình', 'IT'),
('B1', N'Nguyễn Lan',   'HR'),
('D1', N'Mai Tuấn Anh', 'HR'),
('C1', N'Hà Thị Lan',   'HR'),
('C2', N'Lê Tú Chinh',  'SALE'),
('D2', N'Trần Văn Toàn','HR'),
('A3', N'Trần Văn Nam', 'IT'),
('B2', N'Huỳnh Anh',    'SALE');
GO

/* Bảng lương Tháng 10 (giả sử kỳ 2024-10-01) */
DECLARE @Month DATE = '2024-10-01';
INSERT INTO dbo.Payroll(EmployeeCode, PayrollMonth, WorkingDays, DaysOffWithPay, DaysOffWithoutPay, BasicSalary, GrossSalary, NetSalary, Note) VALUES
('A1', @Month, 22, 0, 0, 1000, 22000, 20000, NULL),
('A2', @Month, 21, 1, 0, 1200, 26400, 23000, NULL),
('B1', @Month, 20, 1, 1,  600, 13200, 12000, NULL),
('D1', @Month, 20, 1, 0,  500, 11000, 10000, NULL),
('C1', @Month, 22, 0, 0,  500, 11000, 10000, NULL),
('C2', @Month, 22, 0, 0, 1200, 26400, 23000, NULL),
('D2', @Month, 22, 0, 0,  500, 11000, 10000, NULL),
('A3', @Month, 22, 0, 0, 1200, 26400, 23000, NULL),
('B2', @Month, 21, 1, 0, 1200, 26400, 23000, NULL);
GO

/*** 4) STORED PROCEDURE: Tổng lương theo phòng ban ***/
CREATE OR ALTER PROCEDURE dbo.usp_TotalSalaryByDepartment
    @PayrollMonth DATE
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        e.DepartmentCode,
        SUM(p.GrossSalary) AS TotalGrossSalary,
        SUM(p.NetSalary)   AS TotalNetSalary,
        COUNT(DISTINCT e.EmployeeCode) AS EmployeeCount
    FROM dbo.Payroll p
    INNER JOIN dbo.Employee e
        ON e.EmployeeCode = p.EmployeeCode
    WHERE p.PayrollMonth = @PayrollMonth
    GROUP BY e.DepartmentCode
    ORDER BY e.DepartmentCode ASC;
END
GO

/* Kiểm thử nhanh:
EXEC dbo.usp_TotalSalaryByDepartment '2024-10-01';
*/

/*** 5) TRUY VẤN THAM KHẢO ***/
/* Toàn bộ dữ liệu đã nhập */
-- SELECT * FROM dbo.Department;
-- SELECT * FROM dbo.Employee;
-- SELECT * FROM dbo.Payroll ORDER BY EmployeeCode;