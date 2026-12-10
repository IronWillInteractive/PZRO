--- Phase 3 — data-driven Smith recipes (craftRecipe stubs generated from rows).
Redemption = Redemption or {}
Redemption.RecipeSmith = Redemption.RecipeSmith or {}

Redemption.RecipeSmith.RECIPES = {
    {
        id = "Redemption.OmeletSmith",
        display = "Smith Omelet",
        minCooking = nil, -- TODO_IRONWILL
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