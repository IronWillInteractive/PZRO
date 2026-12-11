Redemption = Redemption or {}
Redemption.RecipeSmith = Redemption.RecipeSmith or {}

Redemption.RecipeSmith.RECIPES = {
    {
        id = "Redemption.OmeletSmith",
        display = "Smith Omelet",
        minCooking = 1,
        ingredients = { "Base.Egg", "Base.Egg" },
        tags = { "base:egg" },
        smithTier = 1,
    },
}

function Redemption.RecipeSmith.getRecipe(id)
    for _, r in ipairs(Redemption.RecipeSmith.RECIPES) do
        if r.id == id then return r end
    end
end

return Redemption.RecipeSmith