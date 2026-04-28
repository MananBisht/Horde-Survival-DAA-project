#include <Godot/godot.hpp> 
#include <Godot/classes/node2d.hpp>
#include <Godot/variant/vector2i.hpp> 
#include <Godot/variant/packed_vector2_array.hpp> 
#include <Godot/variant/string.hpp> 
#include <Godot/variant/utility_functions.hpp> 
#include <queue> 
#include <map> 
#include <vector>
#include <iostream> 
// Jenova SDK 
#include <JenovaSDK.h> 
// Namespaces 
using namespace std ; 
using namespace godot; 
using namespace jenova::sdk;
// Start Jenova Script
JENOVA_SCRIPT_BEGIN
PackedVector2Array path;

void bfs(Vector2i start, Vector2i goal)
{
	const int W = 10;
	const int H = 10;

	std::vector<std::vector<int>> grid(H, std::vector<int>(W, 0));

	grid[4][4] = 1;
	grid[4][5] = 1;
	grid[4][6] = 1;

	bool visited[H][W] = { false };
	std::map<std::pair<int,int>, std::pair<int,int>> parent;
	std::queue<Vector2i> q;

	q.push(start);
	visited[start.y][start.x] = true;

	int dx[4] = {1,-1,0,0};
	int dy[4] = {0,0,1,-1};

	bool found = false;

	while (!q.empty())
	{
		Vector2i cur = q.front();
		q.pop();

		if (cur == goal)
		{
			found = true;
			break;
		}

		for (int i = 0; i < 4; i++)
		{
			int nx = cur.x + dx[i];
			int ny = cur.y + dy[i];

			if (nx >= 0 && ny >= 0 && nx < W && ny < H)
			{
				if (!visited[ny][nx] && grid[ny][nx] == 0)
				{
					visited[ny][nx] = true;
					q.push(Vector2i(nx, ny));
					parent[{nx, ny}] = {cur.x, cur.y};
				}
			}
		}
	}

	if (!found)
	{
		UtilityFunctions::print("No path found");
		return;
	}

	std::pair<int,int> cur = {goal.x, goal.y};

	while (!(cur.first == start.x && cur.second == start.y))
	{
		path.push_back(Vector2i(cur.first, cur.second));
		cur = parent[cur];
	}

	path.push_back(start);
}

void _ready()
{
	UtilityFunctions::print("READY WORKED");

	bfs(Vector2i(0,0), Vector2i(7,7));
	auto child = GetNode<Node2D>(".");

	UtilityFunctions::print(child->get_name());
	
}

JENOVA_SCRIPT_END
