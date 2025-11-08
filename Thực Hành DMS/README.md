# ABC Company – SQL Server Exam Practice

## Hướng dẫn nộp
- File chính: `abc_payroll_exam.sql`
- Chạy toàn bộ script trên Microsoft SQL Server (SSMS).
- Script sẽ: tạo DB `ABCCompany`, tạo bảng đã chuẩn hoá (Department, Employee, Payroll),
  chèn dữ liệu tháng 10, và tạo thủ tục `dbo.usp_TotalSalaryByDepartment`.

## Cách kiểm thử
```sql
USE ABCCompany;
GO
EXEC dbo.usp_TotalSalaryByDepartment '2024-10-01';
```
Sẽ trả về tổng **GrossSalary** và **NetSalary** theo `DepartmentCode` (sắp xếp tăng dần).

## Ghi chú
- Các số tiền dùng đơn vị theo đề (giữ nguyên như bảng đề bài).
- Có ràng buộc UNIQUE (EmployeeCode, PayrollMonth) để tránh trùng bảng lương cho cùng kỳ.