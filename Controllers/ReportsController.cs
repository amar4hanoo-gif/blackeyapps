using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Dapper;
using StoreAPI.Services;

namespace StoreAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class ReportsController : ControllerBase
{
    private readonly DatabaseSettingsService _dbSettings;

    public ReportsController(DatabaseSettingsService dbSettings)
    {
        _dbSettings = dbSettings;
    }

    [HttpGet("profit")]
    public async Task<IActionResult> GetProfit([FromQuery] DateTime from, [FromQuery] DateTime to)
    {
        try
        {
            var connectionString = _dbSettings.GetConnectionString();
            using var conn = new SqlConnection(connectionString);

            var toDate = to.AddDays(1);

            var totalSales = await conn.ExecuteScalarAsync<decimal?>(
                "SELECT ISNULL(SUM(TotalAmount), 0) FROM Sales WHERE SaleDate >= @From AND SaleDate < @To",
                new { From = from, To = toDate }) ?? 0;

            var totalCost = await conn.ExecuteScalarAsync<decimal?>(
                @"SELECT ISNULL(SUM(sd.Quantity * i.PurchasePrice), 0) 
                  FROM SaleDetails sd
                  INNER JOIN Sales s ON sd.SaleID = s.SaleID
                  LEFT JOIN Items i ON sd.Barcode = i.Barcode
                  WHERE s.SaleDate >= @From AND s.SaleDate < @To",
                new { From = from, To = toDate }) ?? 0;

            var totalExpenses = await conn.ExecuteScalarAsync<decimal?>(
                "SELECT ISNULL(SUM(Amount), 0) FROM StoreExpenses WHERE ExpenseDate >= @From AND ExpenseDate < @To",
                new { From = from, To = toDate }) ?? 0;

            var grossProfit = totalSales - totalCost;
            var netProfit = grossProfit - totalExpenses;

            return Ok(new
            {
                success = true,
                data = new
                {
                    fromDate = from,
                    toDate = to,
                    totalSales,
                    totalCost,
                    grossProfit,
                    totalExpenses,
                    netProfit,
                    profitMargin = totalSales > 0 ? (netProfit / totalSales) * 100 : 0
                }
            });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }

    [HttpGet("expenses")]
    public async Task<IActionResult> GetExpenses([FromQuery] DateTime from, [FromQuery] DateTime to)
    {
        try
        {
            var connectionString = _dbSettings.GetConnectionString();
            using var conn = new SqlConnection(connectionString);
            var toDate = to.AddDays(1);

            var expenses = await conn.QueryAsync<dynamic>(
                @"SELECT ExpenseID, Description, Amount, ExpenseDate, PaymentMethod
                  FROM StoreExpenses
                  WHERE ExpenseDate >= @From AND ExpenseDate < @To
                  ORDER BY ExpenseDate DESC",
                new { From = from, To = toDate });

            var total = await conn.ExecuteScalarAsync<decimal?>(
                "SELECT ISNULL(SUM(Amount), 0) FROM StoreExpenses WHERE ExpenseDate >= @From AND ExpenseDate < @To",
                new { From = from, To = toDate }) ?? 0;

            return Ok(new
            {
                success = true,
                data = new { total, expenses }
            });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }

    [HttpGet("customers")]
    public async Task<IActionResult> GetCustomers()
    {
        try
        {
            var connectionString = _dbSettings.GetConnectionString();
            using var conn = new SqlConnection(connectionString);

            var customers = await conn.QueryAsync<dynamic>(
                @"SELECT c.CustomerID, c.CustomerName, c.PhoneNumber,
                         ISNULL(SUM(s.TotalAmount), 0) as TotalPurchases,
                         ISNULL(SUM(s.PaidAmount), 0) as TotalPaid,
                         ISNULL(SUM(s.RemainingAmount), 0) as Balance,
                         COUNT(s.SaleID) as InvoicesCount
                  FROM Customers c
                  LEFT JOIN Sales s ON c.CustomerName = s.CustomerName
                  GROUP BY c.CustomerID, c.CustomerName, c.PhoneNumber
                  ORDER BY TotalPurchases DESC");

            return Ok(new { success = true, data = customers });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }
}