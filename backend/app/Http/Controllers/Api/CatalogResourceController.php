<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Http\Response;

abstract class CatalogResourceController extends Controller
{
    /**
     * @return class-string<Model>
     */
    abstract protected function modelClass(): string;

    /**
     * @return class-string<JsonResource>
     */
    abstract protected function resourceClass(): string;

    /**
     * @return array<string, mixed>
     */
    abstract protected function rules(Request $request, ?Model $instance = null): array;

    public function index()
    {
        $model = $this->modelClass();

        return $this->resourceClass()::collection($model::query()->orderBy('id')->get());
    }

    public function show(string $id)
    {
        $model = $this->modelClass();

        return new ($this->resourceClass())($model::query()->findOrFail($id));
    }

    public function store(Request $request)
    {
        $model = $this->modelClass();
        $instance = $model::query()->create($request->validate($this->rules($request)));

        return (new ($this->resourceClass())($instance))->response()->setStatusCode(201);
    }

    public function update(Request $request, string $id)
    {
        $model = $this->modelClass();
        $instance = $model::query()->findOrFail($id);
        $instance->update($request->validate($this->rules($request, $instance)));

        return new ($this->resourceClass())($instance->fresh());
    }

    public function destroy(string $id): Response
    {
        $model = $this->modelClass();
        $model::query()->findOrFail($id)->delete();

        return response()->noContent();
    }
}
