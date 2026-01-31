using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Dapper;
using StoreAPI.Services;

namespace StoreAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class DashboardController : ControllerBase
{
    private readonly DatabaseSettingsService _dbSettings;

    public DashboardController(DatabaseSettingsService dbSettings)
    {
        _dbSettings = dbSettings;
    }

    [HttpGet("summary")]
    public async Task<IActionResult> GetSummary()
    {
        try
        {
            var connectionString = _dbSettings.GetConnectionString();
            using var conn = new SqlConnection(connectionString);
            
            await conn.OpenAsync();
            
            var today = DateTime.Today;

            // مبيعات اليوم
            var todaySales = await conn.ExecuteScalarAsync<decimal?>(
                "SELECT ISNULL(SUM(TotalAmount), 0) FROM Sales WHERE CAST(SaleDate AS DATE) = @Date",
                new { Date = today }) ?? 0;

            // عدد الفواتير
            var invoicesCount = await conn.ExecuteScalarAsync<int>(
                "SELECT COUNT(*) FROM Sales WHERE CAST(SaleDate AS DATE) = @Date",
                new { Date = today });

            // المصروفات
            var expenses = await conn.ExecuteScalarAsync<decimal?>(
                "SELECT ISNULL(SUM(Amount), 0) FROM StoreExpenses WHERE CAST(ExpenseDate AS DATE) = @Date",
                new { Date = today }) ?? 0;

            // نقص المخزون
            var lowStock = await conn.ExecuteScalarAsync<int>(
                "SELECT COUNT(*) FROM Items WHERE Quantity <= 5");

            // حساب التكلفة والربح
            var todayCost = await conn.ExecuteScalarAsync<decimal?>(
                @"SELECT ISNULL(SUM(sd.Quantity * i.PurchasePrice), 0) 
                  FROM SaleDetails sd
                  INNER JOIN Sales s ON sd.SaleID = s.SaleID
                  LEFT JOIN Items i ON sd.Barcode = i.Barcode
                  WHERE CAST(s.SaleDate AS DATE) = @Date",
                new { Date = today }) ?? 0;

            // مبيعات الأسبوع
            var weekChart = await conn.QueryAsync<dynamic>(
                @"SELECT FORMAT(SaleDate, 'MM/dd') as label, 
                         ISNULL(SUM(TotalAmount), 0) as value
                  FROM Sales 
                  WHERE SaleDate >= DATEADD(DAY, -7, GETDATE())
                  GROUP BY FORMAT(SaleDate, 'MM/dd'), CAST(SaleDate AS DATE)
                  ORDER BY CAST(SaleDate AS DATE)");

            // الأصناف الأكثر مبيعاً
            var topProducts = await conn.QueryAsync<dynamic>(
                @"SELECT TOP 5 ProductName as productName, 
                         SUM(Quantity) as quantity, 
                         SUM(Total) as total
                  FROM SaleDetails
                  GROUP BY ProductName
                  ORDER BY SUM(Quantity) DESC");

            return Ok(new
            {
                success = true,
                data = new
                {
                    todaySales,
                    todayProfit = todaySales - todayCost,
                    todayExpenses = expenses,
                    todayInvoicesCount = invoicesCount,
                    lowStockCount = lowStock,
                    cashBalance = todaySales - expenses,
                    salesChart = weekChart,
                    topProducts
                }
            });
        }
        catch (Exception ex)
        {
            Console.WriteLine($"❌ Dashboard Error: {ex}");
            return Ok(new { success = false, message = ex.Message });
        }
    }
}