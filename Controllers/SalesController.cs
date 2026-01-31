using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Dapper;
using StoreAPI.Services;

namespace StoreAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class SalesController : ControllerBase
{
    private readonly DatabaseSettingsService _dbSettings;

    public SalesController(DatabaseSettingsService dbSettings)
    {
        _dbSettings = dbSettings;
    }

    [HttpGet]
    public async Task<IActionResult> GetSales(
        [FromQuery] DateTime? from,
        [FromQuery] DateTime? to,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20)
    {
        try
        {
            var connectionString = _dbSettings.GetConnectionString();
            using var conn = new SqlConnection(connectionString);

            var fromDate = from ?? DateTime.Today.AddDays(-30);
            var toDate = (to ?? DateTime.Today).AddDays(1);
            var offset = (page - 1) * pageSize;

            var sales = await conn.QueryAsync<dynamic>(
                @"SELECT SaleID, SaleDate, CustomerName, TotalAmount, 
                         InvoiceType, Username, Status, PaidAmount, RemainingAmount
                  FROM Sales
                  WHERE SaleDate >= @From AND SaleDate < @To
                  ORDER BY SaleDate DESC
                  OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY",
                new { From = fromDate, To = toDate, Offset = offset, PageSize = pageSize });

            var total = await conn.ExecuteScalarAsync<int>(
                "SELECT COUNT(*) FROM Sales WHERE SaleDate >= @From AND SaleDate < @To",
                new { From = fromDate, To = toDate });

            return Ok(new { success = true, data = sales, totalCount = total });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }

    [HttpGet("{id}")]
    public async Task<IActionResult> GetSale(int id)
    {
        try
        {
            var connectionString = _dbSettings.GetConnectionString();
            using var conn = new SqlConnection(connectionString);

            var sale = await conn.QueryFirstOrDefaultAsync<dynamic>(
                "SELECT * FROM Sales WHERE SaleID = @Id", new { Id = id });

            if (sale == null)
                return Ok(new { success = false, message = "الفاتورة غير موجودة" });

            var details = await conn.QueryAsync<dynamic>(
                "SELECT * FROM SaleDetails WHERE SaleID = @Id", new { Id = id });

            return Ok(new
            {
                success = true,
                data = new
                {
                    sale.SaleID,
                    sale.SaleDate,
                    sale.CustomerName,
                    sale.TotalAmount,
                    sale.InvoiceType,
                    sale.PaidAmount,
                    sale.RemainingAmount,
                    details
                }
            });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }

    [HttpGet("report")]
    public async Task<IActionResult> GetReport([FromQuery] DateTime from, [FromQuery] DateTime to)
    {
        try
        {
            var connectionString = _dbSettings.GetConnectionString();
            using var conn = new SqlConnection(connectionString);

            var toDate = to.AddDays(1);

            var totalSales = await conn.ExecuteScalarAsync<decimal?>(
                "SELECT ISNULL(SUM(TotalAmount), 0) FROM Sales WHERE SaleDate >= @From AND SaleDate < @To",
                new { From = from, To = toDate }) ?? 0;

            var totalCash = await conn.ExecuteScalarAsync<decimal?>(
                "SELECT ISNULL(SUM(CashAmount), 0) FROM Sales WHERE SaleDate >= @From AND SaleDate < @To",
                new { From = from, To = toDate }) ?? 0;

            var totalCard = await conn.ExecuteScalarAsync<decimal?>(
                "SELECT ISNULL(SUM(CardAmount), 0) FROM Sales WHERE SaleDate >= @From AND SaleDate < @To",
                new { From = from, To = toDate }) ?? 0;

            var count = await conn.ExecuteScalarAsync<int>(
                "SELECT COUNT(*) FROM Sales WHERE SaleDate >= @From AND SaleDate < @To",
                new { From = from, To = toDate });

            return Ok(new
            {
                success = true,
                data = new
                {
                    fromDate = from,
                    toDate = to,
                    totalSales,
                    totalCash,
                    totalCard,
                    invoicesCount = count,
                    averageInvoice = count > 0 ? totalSales / count : 0
                }
            });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }
}