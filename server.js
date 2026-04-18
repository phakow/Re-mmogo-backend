//connection of the api layer from the userRoute
app.use("/api/users", requires("./routes/userRoutes"));