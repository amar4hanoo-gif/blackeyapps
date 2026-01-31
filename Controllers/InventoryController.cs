using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Dapper;
using StoreAPI.Services;

namespace StoreAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class InventoryController : ControllerBase
{
    private readonly DatabaseSettingsService _dbSettings;

    public InventoryController(DatabaseSettingsService dbSettings)
    {
        _dbSettings = dbSettings;
    }

    [HttpGet("items")]
    public async Task<IActionResult> GetItems(
        [FromQuery] string? search,
        [FromQuery] int? categoryId,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20)
    {
        try
        {
            var connectionString = _dbSettings.GetConnectionString();
            using var conn = new SqlConnection(connectionString);

            var offset = (page - 1) * pageSize;

            var sql = @"SELECT i.ItemID, i.Barcode, i.ItemName, i.Quantity, 
                               i.PurchasePrice, i.SellingPrice, i.CategoryID,
                               c.CategoryName
                        FROM Items i
                        LEFT JOIN Categories c ON i.CategoryID = c.CategoryID
                        WHERE 1=1";

            if (!string.IsNullOrEmpty(search))
                sql += " AND (i.ItemName LIKE @Search OR i.Barcode LIKE @Search)";
            if (categoryId.HasValue)
                sql += " AND i.CategoryID = @CategoryId";

            sql += " ORDER BY i.ItemName OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY";

            var items = await conn.QueryAsync<dynamic>(sql, new
            {
                Search = $"%{search}%",
                CategoryId = categoryId,
                Offset = offset,
                PageSize = pageSize
            });

            return Ok(new { success = true, data = items });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }

    [HttpGet("categories")]
    public async Task<IActionResult> GetCategories()
    {
        try
        {
            var connectionString = _dbSettings.GetConnectionString();
            using var conn = new SqlConnection(connectionString);

            var categories = await conn.QueryAsync<dynamic>(
                @"SELECT c.CategoryID, c.CategoryName, COUNT(i.ItemID) as ItemsCount
                  FROM Categories c
                  LEFT JOIN Items i ON c.CategoryID = i.CategoryID
                  GROUP BY c.CategoryID, c.CategoryName
                  ORDER BY c.CategoryName");

            return Ok(new { success = true, data = categories });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }

    [HttpGet("low-stock")]
    public async Task<IActionResult> GetLowStock()
    {
        try
        {
            var connectionString = _dbSettings.GetConnectionString();
            using var conn = new SqlConnection(connectionString);

            var items = await conn.QueryAsync<dynamic>(
                @"SELECT ItemID, Barcode, ItemName, Quantity, 5 as MinQuantity
                  FROM Items WHERE Quantity <= 5 ORDER BY Quantity");

            return Ok(new { success = true, data = items });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }

    [HttpGet("stats")]
    public async Task<IActionResult> GetStats()
    {
        try
        {
            var connectionString = _dbSettings.GetConnectionString();
            using var conn = new SqlConnection(connectionString);

            var totalItems = await conn.ExecuteScalarAsync<int>("SELECT COUNT(*) FROM Items");
            var totalValue = await conn.ExecuteScalarAsync<decimal?>(
                "SELECT ISNULL(SUM(Quantity * PurchasePrice), 0) FROM Items") ?? 0;
            var lowStockCount = await conn.ExecuteScalarAsync<int>(
                "SELECT COUNT(*) FROM Items WHERE Quantity <= 5");

            return Ok(new
            {
                success = true,
                data = new { totalItems, totalValue, lowStockCount }
            });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }
}