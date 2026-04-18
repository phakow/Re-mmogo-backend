const createUser = async (req, res) => {
    try {

    res.status(201).json({ message: 'User created successfully' });
    } catch (error) {
        res.status(500).json({ error: 'Failed to create user' });
    }
};

module.exports = { createUser };
